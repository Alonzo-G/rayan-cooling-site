#!/bin/bash
for p in "" cooling-vests/ faq/ contact/; do
  n=$(curl -sk "https://www.rayanglb.com/$p" | grep -c 'application/ld+json')
  echo "/$p ld+json: $n"
done
curl -sk https://www.rayanglb.com/ | grep -c 'hreflang' || true
