#!/bin/bash
# Align protocol options: give ppepro 410/444 block the same ssl params as others.
# The warning fires because this is the FIRST 443 block nginx processes (alphabetical:
# ppepro < rayan < ruiyang) and it lacks http2, so later blocks "redefine" options.
sed -i 's/    listen 443 ssl;/    listen 443 ssl http2;/' /etc/nginx/sites-enabled/ppepro-decommissioned
nginx -t 2>&1 && nginx -s reload 2>&1
sleep 1
echo "=== reload warning check ==="
tail -5 /var/log/nginx/error.log
echo "=== all sites still 200 ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ -o /dev/null -w "rayan:%{http_code}\n"
