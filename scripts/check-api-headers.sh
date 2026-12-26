#!/bin/bash
curl -skI -X POST https://www.rayanglb.com/api/inquiry -d 'x=1' 2>/dev/null | tr -d '\r' | grep -iE 'HTTP/|cache-control|content-type'
