#!/bin/bash
set -e
mkdir -p /root/nginx-backups
mv /etc/nginx/sites-enabled/rayan-cooling.bak.* /root/nginx-backups/ 2>/dev/null || true
nginx -t 2>&1 | grep -E "ok|successful"
nginx -s reload
sleep 1
echo "=== warnings gone? ==="
tail -3 /var/log/nginx/error.log
echo "=== final smoke ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -o /dev/null -w "home:%{http_code} " https://www.rayanglb.com/
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -o /dev/null -w "404page:%{http_code} " https://www.rayanglb.com/nonexistent/
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -X POST https://www.rayanglb.com/api/inquiry -H "Content-Type: application/json" -d '{}' -o /dev/null -w "api:%{http_code}\n"
