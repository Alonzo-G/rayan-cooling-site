#!/bin/bash
set -e
rm -rf /var/www/rayan-cooling/web/*
tar -xzf /tmp/rc.tar.gz -C /var/www/rayan-cooling/web
chown -R www-data:www-data /var/www/rayan-cooling
cp /etc/nginx/sites-enabled/rayan-cooling /etc/nginx/sites-enabled/rayan-cooling.bak.$(date +%s)
cp /tmp/nginx-rayan-cooling.conf /etc/nginx/sites-enabled/rayan-cooling
nginx -t 2>&1 | tail -1
nginx -s reload
sleep 1
echo "=== 404 page now ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -o /dev/null -w "code:%{http_code} " https://www.rayanglb.com/nonexistent/
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -I https://www.rayanglb.com/nonexistent/ | grep -iE "x-robots-tag|x-content-type" 
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/nonexistent/ | grep -oE "<title>[^<]*" | head -1
echo "=== home still fine ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -o /dev/null -w "home:%{http_code}\n" https://www.rayanglb.com/
echo "=== api rate limit active (11 rapid posts -> expect some 503) ==="
for i in $(seq 1 12); do curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -X POST https://www.rayanglb.com/api/inquiry -H "Content-Type: application/json" -d '{}' -o /dev/null -w "%{http_code} "; done; echo
