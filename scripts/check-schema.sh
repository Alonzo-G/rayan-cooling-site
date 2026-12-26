#!/bin/bash
echo "=== FAQPage on /faq/ ==="
curl -sk https://www.rayanglb.com/faq/ | grep -c 'FAQPage'
echo "=== Product on 5 category pages ==="
for p in cooling-vests cooling-neck-wraps cooling-seat-cushions pet-cooling cold-chain-packs; do
  n=$(curl -sk "https://www.rayanglb.com/$p/" | grep -o '"@type":"[A-Za-z]*"' | sort -u | tr '\n' ' ')
  echo "$p: $n"
done
echo "=== JSON-LD validity spot check (parse FAQ) ==="
curl -sk https://www.rayanglb.com/faq/ | grep -o '<script type="application/ld+json">[^<]*</script>' | sed 's/<[^>]*>//g' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("VALID", d["@type"], len(d["mainEntity"]), "questions")' 2>/dev/null || echo PARSE-FAIL
