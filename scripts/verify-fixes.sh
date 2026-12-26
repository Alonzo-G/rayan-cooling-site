#!/bin/bash
echo "=== title (hex check for U+FFFD) ==="
curl -sk https://www.rayanglb.com/ | grep -oE '<title>[^<]*' | grep -c $'\xef\xbf\xbd' || echo "CLEAN: no replacement char"
echo "=== canonical + og:image ==="
curl -sk https://www.rayanglb.com/ | grep -oE '<link rel="canonical"[^>]*|og:image" content="[^"]*' | head -3
echo "=== sitemap domains ==="
curl -sk https://www.rayanglb.com/sitemap-0.xml | grep -oE '<loc>https://[^/]*' | sort -u
echo "=== HSTS header ==="
curl -skI https://www.rayanglb.com/ | grep -i strict-transport
echo "=== og image accessible ==="
curl -sk -o /dev/null -w '%{http_code} %{content_type}\n' https://www.rayanglb.com/og-cover.png
