#!/bin/bash
rm -rf /var/www/rayan-cooling/web/*
tar -xzf /tmp/rc.tar.gz -C /var/www/rayan-cooling/web
chown -R www-data:www-data /var/www/rayan-cooling
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 -o /dev/null -w "ico:%{http_code} " https://www.rayanglb.com/favicon.ico
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ | grep -o 'logo-mark">[^<]*' | head -1
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ -o /dev/null -w " home:%{http_code}\n"
