#!/bin/bash
ps aux | grep "nginx: master" | grep -v grep
which nginx
nginx -V 2>&1 | tr ' ' '\n' | grep -E "conf-path|gzip" | head -5
