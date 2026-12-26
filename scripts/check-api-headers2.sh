#!/bin/bash
curl -sk -D /tmp/h.txt -o /dev/null -X POST https://www.rayanglb.com/api/inquiry -d 'x=1'
cat /tmp/h.txt
