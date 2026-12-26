#!/bin/bash
curl -sk https://www.rayanglb.com/ -o /tmp/pg.html
echo "lang: $(grep -oE '<html[^>]*lang="[^"]*"' /tmp/pg.html | head -1)"
echo "imgs total: $(grep -c '<img' /tmp/pg.html)"
echo "imgs missing alt: $(grep -oE '<img[^>]*>' /tmp/pg.html | grep -vc 'alt=')"
echo "ext links no rel: $(grep -oE '<a [^>]*href="https?://' /tmp/pg.html | wc -l)"
echo "viewport: $(grep -c 'name="viewport"' /tmp/pg.html)"
echo "canonical: $(grep -c 'rel="canonical"' /tmp/pg.html)"
echo "og tags: $(grep -c 'property="og:' /tmp/pg.html)"
# byte weight comparison
for u in "" cooling-vests/; do
  echo "/$u html bytes: $(curl -sk "https://www.rayanglb.com/$u" | wc -c)"
  echo "/$u gzip bytes: $(curl -sk -H 'Accept-Encoding: gzip' "https://www.rayanglb.com/$u" -o /dev/null -w '%{size_download}')"
done
