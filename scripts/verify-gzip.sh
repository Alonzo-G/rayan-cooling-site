#!/bin/bash
echo "=== nginx alive ==="
systemctl is-active nginx
echo "=== origin gzip test ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -H "Accept-Encoding: gzip" https://www.rayanglb.com/ -o /dev/null -w "html size:%{size_download}\n"
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ -o /dev/null -w "html raw:%{size_download}\n"
echo "=== site still OK ==="
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ -o /dev/null -w "%{http_code}\n"
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/api/inquiry -X POST -o /dev/null -w "api:%{http_code}\n"
echo "=== warn line 35 source ==="
sed -n '33,37p' /etc/nginx/sites-enabled/rayan-cooling
