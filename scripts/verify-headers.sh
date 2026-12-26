#!/bin/bash
echo "=== home headers ==="
curl -skI https://www.rayanglb.com/ | grep -iE 'HTTP/|strict-transport|content-security|x-content-type|x-frame|referrer|cache-control'
echo "=== contact headers (must include CSP for Turnstile) ==="
curl -skI https://www.rayanglb.com/contact/ | grep -icE 'strict-transport|content-security|x-content-type|x-frame|referrer|cache-control'
echo "=== security.txt ==="
curl -sk -o /dev/null -w '%{http_code}\n' https://www.rayanglb.com/.well-known/security.txt
curl -sk https://www.rayanglb.com/.well-known/security.txt | head -2
echo "=== hashed asset still immutable ==="
A=$(curl -sk https://www.rayanglb.com/ | grep -oE '/_astro/[^"]*\.css' | head -1)
curl -skI "https://www.rayanglb.com$A" | grep -i 'cache-control'
echo "=== api no-store ==="
curl -sk -o /dev/null -w '%{http_code}\n' -X POST https://www.rayanglb.com/api/inquiry -d 'x=1'
curl -skI -X POST https://www.rayanglb.com/api/inquiry -d 'x=1' | grep -i cache-control
