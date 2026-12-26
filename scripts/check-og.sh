#!/bin/bash
for p in "" cooling-vests/ pet-cooling/ insights/; do
  curl -sk "https://www.rayanglb.com/$p" -o /tmp/pg.html
  echo "/$p"
  echo "  og: $(grep -c 'property="og:' /tmp/pg.html) twitter: $(grep -c 'name="twitter:' /tmp/pg.html)"
done
