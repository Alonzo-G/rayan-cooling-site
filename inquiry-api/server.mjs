// RAYAN COOLING inquiry API — zero-dependency Node 20+ service.
// POST /api/inquiry  (multipart/form-data or x-www-form-urlencoded)
// - validates fields, honeypot
// - stores in SQLite (node:sqlite, Node >=22 only) — see note below
// Node on server is v20: node:sqlite is NOT available, so storage uses a
// tiny JSONL append-only file (inquiries.jsonl) — durable enough for inquiry
// volume, trivially importable later.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const PORT = process.env.PORT ? Number(process.env.PORT) : 3007;
const DATA_DIR = process.env.DATA_DIR || '/var/www/rayan-cooling/data';
const DATA_FILE = path.join(DATA_DIR, 'inquiries.jsonl');
const TURNSTILE_SECRET = process.env.TURNSTILE_SECRET_KEY || '';
const RESEND_API_KEY = process.env.RESEND_API_KEY || '';
const NOTIFY_EMAIL_TO = process.env.NOTIFY_EMAIL_TO || '';
const NOTIFY_EMAIL_FROM = process.env.NOTIFY_EMAIL_FROM || 'inquiries@rayanglb.com';
const LARK_WEBHOOK_URL = process.env.LARK_WEBHOOK_URL || '';
// Canonical siteverify hardening: comma-separated expected frontend hostnames
// (production value must NOT include localhost/127.0.0.1).
const TURNSTILE_HOSTNAMES = (process.env.TURNSTILE_HOSTNAMES ?? '')
  .split(',').map((h) => h.trim()).filter(Boolean);
const EXPECTED_ACTION = 'inquiry';

fs.mkdirSync(DATA_DIR, { recursive: true });

const json = (res, status, body) => {
  const payload = JSON.stringify(body);
  res.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
    'x-content-type-options': 'nosniff',
  });
  res.end(payload);
};

const parseForm = (req) => new Promise((resolve, reject) => {
  const chunks = [];
  let size = 0;
  req.on('data', (c) => {
    size += c.length;
    if (size > 1_000_000) { reject(new Error('too large')); req.destroy(); return; }
    chunks.push(c);
  });
  req.on('end', () => {
    const buf = Buffer.concat(chunks);
    const ctype = req.headers['content-type'] || '';
    if (ctype.includes('application/json')) {
      const text = buf.toString('utf8').replace(/^\uFEFF/, ''); // strip BOM
      try { resolve(JSON.parse(text)); } catch { resolve({}); }
      return;
    }
    // form-urlencoded
    if (ctype.includes('urlencoded')) {
      const p = new URLSearchParams(buf.toString('utf8'));
      const out = {};
      for (const [k, v] of p) out[k] = v;
      out.__categories = p.getAll('categories');
      resolve(out);
      return;
    }
    // multipart/form-data — minimal boundary parser (fields only, no file uploads expected)
    const m = ctype.match(/boundary=(?:"([^"]+)"|([^;]+))/i);
    if (!m) { resolve({}); return; }
    const boundary = Buffer.from('--' + (m[1] || m[2]));
    const out = {};
    const cats = [];
    let start = buf.indexOf(boundary);
    while (start !== -1) {
      const next = buf.indexOf(boundary, start + boundary.length);
      if (next === -1) break;
      const segment = buf.subarray(start + boundary.length + 2, next - 2); // skip \r\n
      const headerEnd = segment.indexOf('\r\n\r\n');
      if (headerEnd !== -1) {
        const header = segment.subarray(0, headerEnd).toString('utf8');
        const nameMatch = header.match(/name="([^"]+)"/);
        if (nameMatch) {
          const value = segment.subarray(headerEnd + 4).toString('utf8');
          if (nameMatch[1] === 'categories') cats.push(value);
          else out[nameMatch[1]] = value;
        }
      }
      start = next;
    }
    out.__categories = cats;
    resolve(out);
  });
  req.on('error', reject);
});

const saveRecord = (record) => {
  fs.appendFileSync(DATA_FILE, JSON.stringify(record) + '\n', 'utf8');
};

const notify = async (record, text) => {
  const jobs = [];
  if (RESEND_API_KEY && NOTIFY_EMAIL_TO) {
    jobs.push(fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: { authorization: `Bearer ${RESEND_API_KEY}`, 'content-type': 'application/json' },
      body: JSON.stringify({
        from: NOTIFY_EMAIL_FROM,
        to: NOTIFY_EMAIL_TO,
        subject: `New B2B inquiry: ${record.name} (${record.country})`,
        text,
        reply_to: record.email,
      }),
    }).catch(() => {}));
  }
  if (LARK_WEBHOOK_URL) {
    jobs.push(fetch(LARK_WEBHOOK_URL, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ msg_type: 'text', content: { text } }),
    }).catch(() => {}));
  }
  await Promise.allSettled(jobs);
};

const server = http.createServer(async (req, res) => {
  if (req.method !== 'POST' || !req.url.startsWith('/api/inquiry')) {
    return json(res, 404, { status: 'error', message: 'Not found.' });
  }
  let form;
  try { form = await parseForm(req); } catch {
    return json(res, 413, { status: 'error', message: 'Payload too large.' });
  }

  if ((form.company_website || '').trim()) {
    return json(res, 400, { status: 'error', message: 'Submission rejected.' });
  }

  const get = (k) => String(form[k] ?? '').trim();
  const name = get('name'), email = get('email'), country = get('country'),
        buyerType = get('buyerType'), message = get('message');
  const categories = Array.isArray(form.__categories) ? form.__categories.filter(Boolean) : [];

  if (!name || !email || !country || !buyerType || message.length < 20) {
    return json(res, 400, { status: 'error', message: 'Please complete all required fields. Project description needs at least 20 characters.' });
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return json(res, 400, { status: 'error', message: 'Please enter a valid business email.' });
  }
  if (message.length > 4000) {
    return json(res, 400, { status: 'error', message: 'Project description is too long (max 4000 characters).' });
  }

  const token = get('cf-turnstile-response');
  if (TURNSTILE_SECRET) {
    if (typeof token !== 'string' || token.length === 0 || token.length > 2048 || TURNSTILE_HOSTNAMES.length === 0) {
      return json(res, 400, { status: 'error', message: 'Bot check failed. Please retry the check and submit again.' });
    }
    try {
      const verify = await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify', {
        method: 'POST',
        headers: { 'content-type': 'application/x-www-form-urlencoded' },
        signal: AbortSignal.timeout(10_000),
        body: new URLSearchParams({
          secret: TURNSTILE_SECRET,
          response: token,
          remoteip: (req.headers['x-forwarded-for'] || '').split(',')[0].trim() || req.socket.remoteAddress || '',
        }),
      });
      const outcome = await verify.json();
      if (!outcome.success || outcome.action !== EXPECTED_ACTION || !TURNSTILE_HOSTNAMES.includes(outcome.hostname)) {
        return json(res, 400, { status: 'error', message: 'Bot check failed. Please retry the check and submit again.' });
      }
    } catch {
      return json(res, 503, { status: 'error', message: 'Verification service unavailable. Please try again shortly.' });
    }
  }

  const record = {
    id: crypto.randomUUID(),
    created_at: new Date().toISOString(),
    name, email,
    company: get('company'),
    country, buyer_type: buyerType,
    categories: categories.join(', '),
    message,
    source: get('source'),
    status: 'new',
  };
  try { saveRecord(record); } catch {
    return json(res, 503, { status: 'error', message: 'We could not record your inquiry. Please try again shortly.' });
  }

  const text = [
    `New inquiry ${record.id}`,
    `Name: ${record.name}`,
    `Email: ${record.email}`,
    `Company: ${record.company || '-'}`,
    `Country: ${record.country}`,
    `Buyer type: ${record.buyer_type}`,
    `Categories: ${record.categories || '-'}`,
    `Message: ${record.message}`,
    record.source ? `Source: ${record.source}` : '',
  ].filter(Boolean).join('\n');
  await notify(record, text);

  return json(res, 200, {
    status: 'received',
    message: 'Thank you. Your inquiry has been received and will be reviewed. This does not create a contract or order.',
  });
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`rayan-cooling inquiry API listening on 127.0.0.1:${PORT}`);
});
