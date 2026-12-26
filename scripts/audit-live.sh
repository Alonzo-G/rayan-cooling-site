#!/bin/bash
# Live site audit — run on server
echo "=== homepage key tags ==="
HTML=$(curl -sk https://www.rayanglb.com/)
echo "$HTML" | grep -oE '<title>[^<]*' | head -1
echo "$HTML" | grep -c 'og:image'
echo "$HTML" | grep -c 'application/ld+json'
echo "$HTML" | grep -c 'favicon'
echo "$HTML" | grep -c '<img [^>]*alt='
echo "=== security/cache headers ==="
curl -skI https://www.rayanglb.com/ | grep -iE 'cache-control|strict-transport|x-frame|x-content|referrer|content-security'
echo "=== 404 handling ==="
curl -sk -o /dev/null -w '%{http_code}\n' https://www.rayanglb.com/nonexistent-page/
echo "=== sitemap ==="
curl -sk https://www.rayanglb.com/sitemap-0.xml | grep -c '<loc>'
echo "=== asset cache check ==="
ASTRO=$(curl -sk https://www.rayanglb.com/ | grep -oE '/_astro/[^"]+\.css' | head -1)
echo "asset: $ASTRO"
curl -skI "https://www.rayanglb.com$ASTRO" | grep -iE 'cache-control|expires'
echo "=== trailing slash redirect ==="
curl -sk -o /dev/null -w '%{http_code}\n' https://www.rayanglb.com/cooling-vests
echo "=== http to https ==="
curl -s -o /dev/null -w '%{http_code}\n' http://www.rayanglb.com/
