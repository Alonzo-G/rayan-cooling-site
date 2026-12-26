// Cloudflare Pages Function: POST /api/inquiry
// Validates Honeypot + Turnstile, stores the inquiry in D1, sends a
// notification email via Resend, and posts to a Feishu webhook.
// Secrets required (wrangler pages secret put / dashboard):
//   TURNSTILE_SECRET_KEY, RESEND_API_KEY, NOTIFY_EMAIL_TO, LARK_WEBHOOK_URL
export const onRequestPost: PagesFunction<{ D1: D1Database }>= async ({ request, env }) => {
  const json = (status: number, body: Record<string, unknown>) =>
    new Response(JSON.stringify(body), {
      status,
      headers: { 'content-type': 'application/json; charset=utf-8' },
    });

  let form: FormData;
  try {
    form = await request.formData();
  } catch {
    return json(400, { status: 'error', message: 'Invalid form submission.' });
  }

  // Honeypot: hidden field must stay empty.
  if ((form.get('company_website') as string | null)?.trim()) {
    return json(400, { status: 'error', message: 'Submission rejected.' });
  }

  const get = (k: string) => ((form.get(k) as string | null) ?? '').trim();
  const name = get('name');
  const email = get('email');
  const country = get('country');
  const buyerType = get('buyerType');
  const message = get('message');
  const token = get('cf-turnstile-response');

  if (!name || !email || !country || !buyerType || message.length < 20) {
    return json(400, {
      status: 'error',
      message: 'Please complete all required fields. Project description needs at least 20 characters.',
    });
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return json(400, { status: 'error', message: 'Please enter a valid business email.' });
  }
  if (message.length > 4000) {
    return json(400, { status: 'error', message: 'Project description is too long (max 4000 characters).' });
  }

  // Turnstile verification (skipped only when the secret is unset, e.g. preview).
  // Canonical hardening: token length, timeout, expected action, hostname allowlist.
  const turnstileSecret = (env as Record<string, string>).TURNSTILE_SECRET_KEY;
  const expectedHostnames = ((env as Record<string, string>).TURNSTILE_HOSTNAMES ?? '')
    .split(',').map((h) => h.trim()).filter(Boolean);
  if (turnstileSecret) {
    if (token.length === 0 || token.length > 2048 || expectedHostnames.length === 0) {
      return json(400, { status: 'error', message: 'Bot check failed. Please retry the check and submit again.' });
    }
    try {
      const verify = await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify', {
        method: 'POST',
        headers: { 'content-type': 'application/x-www-form-urlencoded' },
        signal: AbortSignal.timeout(10_000),
        body: new URLSearchParams({ secret: turnstileSecret, response: token }),
      });
      const outcome = (await verify.json()) as { success?: boolean; action?: string; hostname?: string };
      if (!outcome.success || outcome.action !== 'inquiry' || !expectedHostnames.includes(outcome.hostname ?? '')) {
        return json(400, { status: 'error', message: 'Bot check failed. Please retry the check and submit again.' });
      }
    } catch {
      return json(503, { status: 'error', message: 'Verification service unavailable. Please try again shortly.' });
    }
  }

  const categories = form.getAll('categories').map(String);
  const id = crypto.randomUUID();
  const createdAt = new Date().toISOString();

  // Persist to D1.
  try {
    await env.D1.prepare(
      'INSERT INTO inquiries (id, created_at, name, email, company, country, buyer_type, categories, message, source, status) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11)'
    )
      .bind(
        id,
        createdAt,
        name,
        email,
        get('company'),
        country,
        buyerType,
        JSON.stringify(categories),
        message,
        get('source'),
        'new'
      )
      .run();
  } catch {
    return json(503, { status: 'error', message: 'We could not record your inquiry. Please try again shortly.' });
  }

  // Notifications are best-effort: storage already succeeded.
  const notifyText = [
    `New inquiry ${id}`,
    `Name: ${name}`,
    `Email: ${email}`,
    `Company: ${get('company') || '-'}`,
    `Country: ${country}`,
    `Buyer type: ${buyerType}`,
    `Categories: ${categories.join(', ') || '-'}`,
    `Message: ${message}`,
    get('source') ? `Source: ${get('source')}` : '',
  ].filter(Boolean).join('\n');

  const sendEmail = (async () => {
    const apiKey = (env as Record<string, string>).RESEND_API_KEY;
    const to = (env as Record<string, string>).NOTIFY_EMAIL_TO;
    if (!apiKey || !to) return;
    try {
      await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: { authorization: `Bearer ${apiKey}`, 'content-type': 'application/json' },
        body: JSON.stringify({
          from: 'inquiries@rayanglb.com',
          to,
          subject: `New B2B inquiry: ${name} (${country})`,
          text: notifyText,
          reply_to: email,
        }),
      });
    } catch { /* best effort */ }
  })();

  const sendLark = (async () => {
    const hook = (env as Record<string, string>).LARK_WEBHOOK_URL;
    if (!hook) return;
    try {
      await fetch(hook, {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ msg_type: 'text', content: { text: notifyText } }),
      });
    } catch { /* best effort */ }
  })();

  await Promise.allSettled([sendEmail, sendLark]);

  return json(200, {
    status: 'received',
    message: 'Thank you. Your inquiry has been received and will be reviewed. This does not create a contract or order.',
  });
};
