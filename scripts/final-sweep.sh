#!/bin/bash
# Final full-site sweep
PAGES="cooling-vests cooling-neck-wraps cooling-seat-cushions pet-cooling cold-chain-packs custom-oem factory compliance faq insights contact privacy-policy cookie-policy terms refund-and-sample-policy"
FAIL=0
echo "=== 16 pages ==="
for p in $PAGES; do
  code=$(curl -sk -o /dev/null -w '%{http_code}' "https://www.rayanglb.com/$p/")
  [ "$code" != "200" ] && { echo "FAIL $p -> $code"; FAIL=1; }
done
[ $FAIL -eq 0 ] && echo "ALL 15 subpages 200 (+ home verified separately)"
echo "=== home ==="
curl -sk -o /dev/null -w 'home:%{http_code}\n' https://www.rayanglb.com/
echo "=== security headers ==="
curl -skI https://www.rayanglb.com/ | grep -icE 'strict-transport|content-security|x-content-type|x-frame|referrer-policy'
echo "=== api health ==="
curl -sk -o /dev/null -w 'api-404:%{http_code}\n' https://www.rayanglb.com/api/ 2>/dev/null
curl -sk -X POST https://www.rayanglb.com/api/inquiry -F 'name=Sweep Test' -F 'email=sweep@example.com' -F 'country=FR' -F 'buyerType=Other B2B' -F 'message=Final sweep validation of full site deployment.' -o /dev/null -w 'api-post:%{http_code}\n'
echo "=== systemd service ==="
systemctl is-active rayan-cooling-api
echo "=== disk: inquiry log size ==="
wc -l /var/www/rayan-cooling/data/inquiries.jsonl
