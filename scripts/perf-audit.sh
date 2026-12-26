#!/bin/bash
# Perf & transport audit
echo "=== compression ==="
curl -skI -H 'Accept-Encoding: gzip, br' https://www.rayanglb.com/ | grep -i 'content-encoding\|vary'
echo "=== cache headers (html) ==="
curl -skI https://www.rayanglb.com/ | grep -i 'cache-control\|expires'
echo "=== cache headers (hashed asset) ==="
A=$(curl -sk https://www.rayanglb.com/ | grep -oE '/_astro/[^"]*\.css' | head -1)
echo "asset: $A"
curl -skI "https://www.rayanglb.com$A" | grep -i 'cache-control\|content-encoding\|content-length'
echo "=== page weight (html bytes, gzipped) ==="
curl -sk -H 'Accept-Encoding: gzip' -o /dev/null -w 'home gzip bytes: %{size_download}\n' https://www.rayanglb.com/
echo "=== 404 page ==="
curl -sk -o /dev/null -w 'nonexistent: %{http_code}\n' https://www.rayanglb.com/no-such-page/
echo "=== security.txt / robots / sitemap ==="
for u in /.well-known/security.txt robots.txt sitemap-index.xml; do
  curl -sk -o /dev/null -w "$u: %{http_code}\n" "https://www.rayanglb.com/$u"
done
