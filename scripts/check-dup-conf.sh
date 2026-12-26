#!/bin/bash
# Investigate: conflicting server name warnings — duplicate rayan-cooling configs?
grep -rln "rayanglb" /etc/nginx/sites-enabled/ /etc/nginx/conf.d/ 2>/dev/null
echo "=== snippets ==="
ls /etc/nginx/snippets/ 2>/dev/null
grep -rln "rayanglb" /etc/nginx/snippets/ 2>/dev/null
