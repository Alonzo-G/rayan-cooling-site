#!/bin/bash
echo "=== http version & compression ==="
curl -sk -H 'Accept-Encoding: gzip, br' https://www.rayanglb.com/ -o /dev/null -w 'http:%{http_version} enc:%{content_type} size:%{size_download}\n'
echo "=== redirect chain apex->www ==="
curl -sk -I https://rayanglb.com/ | grep -iE 'HTTP|location'
echo "=== http->https ==="
curl -sk -I http://www.rayanglb.com/ | grep -iE 'HTTP|location'
echo "=== 404 page ==="
curl -sk -o /dev/null -w '%{http_code}\n' https://www.rayanglb.com/nonexistent-page/
echo "=== asset cache ==="
asset=$(curl -sk https://www.rayanglb.com/ | grep -oE '/_astro/[^"]+\.css' | head -1)
echo "asset: $asset"
curl -sk -I "https://www.rayanglb.com$asset" | grep -iE 'HTTP|cache-control|expires'
echo "=== hsts preload ==="
curl -sk -I https://www.rayanglb.com/ | grep -i strict-transport
