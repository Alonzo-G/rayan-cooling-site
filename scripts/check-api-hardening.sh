#!/bin/bash
R="--resolve www.rayanglb.com:443:127.0.0.1"
echo "=== 404 page content ==="
curl -sk $R https://www.rayanglb.com/nonexistent/ | grep -oE "<title>[^<]*" | head -1
echo "=== rate limit conf ==="
cat /etc/nginx/conf.d/rdmats-ratelimit.conf 2>/dev/null | head -20
echo "=== API surface probe ==="
curl -sk $R -X GET https://www.rayanglb.com/api/inquiry -o /dev/null -w "GET:%{http_code} "
curl -sk $R -X POST https://www.rayanglb.com/api/inquiry -H "Content-Type: application/json" -d '{}' -o /dev/null -w "empty-POST:%{http_code} "
curl -sk $R -X POST https://www.rayanglb.com/api/inquiry -H "Content-Type: application/json" -d '{"company":"x","email":"x@x.com","message":"hi","cfToken":"dummy"}' -o /dev/null -w "dummy-token:%{http_code}"
echo
echo "=== API env not leaked ==="
curl -sk $R https://www.rayanglb.com/.env -o /dev/null -w ".env:%{http_code} "
curl -sk $R https://www.rayanglb.com/server.mjs -o /dev/null -w "server.mjs:%{http_code}\n"
echo "=== systemd service ==="
systemctl is-active rayan-cooling-api
