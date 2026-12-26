#!/bin/bash
curl -sk https://www.rayanglb.com/ > /tmp/home.html
echo "=== title ==="
grep -oE '<title>[^<]*' /tmp/home.html | xxd | head -6
echo "=== sitemap urls ==="
curl -sk https://www.rayanglb.com/sitemap-0.xml | grep -oE '<loc>[^<]*' | head -20
echo "=== imgs on home ==="
grep -oE '<img [^>]*>' /tmp/home.html | head -8
echo "=== og tags ==="
grep -oE '<meta property="og:[^>]*' /tmp/home.html
echo "=== internal links sample ==="
grep -oE 'href="/[a-z-]*/"' /tmp/home.html | sort -u | head -20
