#!/bin/bash
curl -sk --resolve www.rayanglb.com:443:127.0.0.1 https://www.rayanglb.com/ | grep -oE 'logo-mark.{0,40}' | head -1
