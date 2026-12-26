#!/bin/bash
echo "=== main nginx.conf gzip lines ==="
grep -n "gzip" /etc/nginx/nginx.conf
echo "=== conf.d files ==="
ls /etc/nginx/conf.d/ 2>/dev/null
echo "=== enabled sites ==="
ls /etc/nginx/sites-enabled/ 2>/dev/null
echo "=== direct origin test (bypass CF) ==="
curl -sk -H "Accept-Encoding: gzip" -H "Host: www.rayanglb.com" https://127.0.0.1/ -o /dev/null -w "size:%{size_download}\n" --resolve x:443:127.0.0.1 2>/dev/null || true
curl -sk --http2 -H "Accept-Encoding: gzip" --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ -o /dev/null -w "origin-gzip size:%{size_download}\n"
