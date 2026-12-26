#!/bin/bash
for u in "" cooling-vests/ faq/ contact/ insights/ factory/ custom-oem/ compliance/; do
  curl -sk "https://www.rayanglb.com/$u" -o /tmp/pg.html
  ttfb=$(curl -sk "https://www.rayanglb.com/$u" -o /dev/null -w "%{time_starttransfer}")
  h1=$(grep -c "<h1" /tmp/pg.html)
  title=$(grep -oE "<title>[^<]*</title>" /tmp/pg.html | head -c 90)
  echo "/$u ttfb=${ttfb}s h1=$h1  $title"
done
