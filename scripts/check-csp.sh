#!/bin/bash
echo "=== external scripts on /contact/ ==="
curl -sk https://www.rayanglb.com/contact/ | grep -oE '<script[^>]*src="[^"]*"' | head -8
echo "=== turnstile refs ==="
curl -sk https://www.rayanglb.com/contact/ | grep -c 'challenges.cloudflare.com' || true
echo "=== inline scripts ==="
curl -sk https://www.rayanglb.com/contact/ | grep -c '<script>' || true
