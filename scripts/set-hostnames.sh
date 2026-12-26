#!/bin/bash
set -e
# Add TURNSTILE_HOSTNAMES to the systemd override if missing
if ! grep -q 'TURNSTILE_HOSTNAMES' /etc/systemd/system/rayan-cooling-api.service.d/override.conf; then
  printf '\n[Service]\nEnvironment=TURNSTILE_HOSTNAMES=www.rayanglb.com\n' >> /etc/systemd/system/rayan-cooling-api.service.d/override.conf
fi
systemctl daemon-reload
systemctl restart rayan-cooling-api
sleep 1
systemctl is-active rayan-cooling-api
# sanity: empty-token POST should be rejected with bot-check message
printf '{"name":"T","email":"t@t.com","country":"US","buyerType":"Other B2B","message":"x"}' > /tmp/t.json
curl -s -X POST http://127.0.0.1:3007/api/inquiry -H 'content-type: application/json' --data-binary @/tmp/t.json | head -c 200; echo
