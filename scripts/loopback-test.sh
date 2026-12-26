#!/bin/bash
printf '{"name":"Local Test","email":"local@test.com","country":"US","buyerType":"Other B2B","message":"Local loopback test bypassing Turnstile via direct port."}' > /tmp/lt.json
curl -s -X POST http://127.0.0.1:3007/api/inquiry -H 'content-type: application/json' --data-binary @/tmp/lt.json -o /tmp/lt-resp.json -w 'direct:%{http_code}\n'
cat /tmp/lt-resp.json; echo
tail -1 /var/www/rayan-cooling/data/inquiries.jsonl
