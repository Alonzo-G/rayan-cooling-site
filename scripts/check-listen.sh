#!/bin/bash
grep -n "listen 443" /etc/nginx/sites-enabled/* /etc/nginx/conf.d/*.conf 2>/dev/null
