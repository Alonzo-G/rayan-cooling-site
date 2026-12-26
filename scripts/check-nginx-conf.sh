#!/bin/bash
# /etc/nginx/nginx.conf missing but nginx is running with it as conf path?
# Check what's actually there:
ls -la /etc/nginx/ | head -20
echo "=== open files of master process ==="
ls -l /proc/28524/cwd 2>/dev/null
cat /proc/28524/cmdline | tr '\0' ' '; echo
echo "=== try alt conf locations ==="
for f in /etc/nginx/conf/nginx.conf /usr/local/nginx/conf/nginx.conf /opt/nginx/conf/nginx.conf; do
  [ -f "$f" ] && echo "FOUND: $f"
done
