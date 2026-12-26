#!/bin/bash
# Canonical validation: dummy-token probe against siteverify using the server secret.
# Expected: success=false with invalid-input-response (NOT invalid-input-secret).
SECRET=$(grep -oP 'TURNSTILE_SECRET_KEY=\K\S+' /etc/systemd/system/rayan-cooling-api.service.d/override.conf | head -1)
python3 - "$SECRET" <<'PY'
import json, sys, urllib.request, urllib.parse
secret = sys.argv[1]
data = urllib.parse.urlencode({"secret": secret, "response": "XXXX.DUMMY.TOKEN.XXXX"}).encode()
req = urllib.request.Request("https://challenges.cloudflare.com/turnstile/v0/siteverify", data=data)
d = json.load(urllib.request.urlopen(req, timeout=10))
codes = d.get("error-codes") or []
ok = d.get("success") is False and "invalid-input-response" in codes and "invalid-input-secret" not in codes
print("SECRET-VALID" if ok else f"SECRET-CHECK-FAILED: {json.dumps(d)}")
PY
# Also confirm the API still rejects empty tokens after restart
printf '{"name":"T","email":"t@t.com","country":"US","buyerType":"Other B2B","message":"%s"}' "$(python3 -c 'print("x"*30)')" > /tmp/t2.json
curl -s -X POST http://127.0.0.1:3007/api/inquiry -H 'content-type: application/json' --data-binary @/tmp/t2.json | head -c 150; echo
