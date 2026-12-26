#!/bin/bash
curl -sk https://www.rayanglb.com/contact/ | grep -oE 'cf-turnstile[a-z-]*' | sort | uniq -c
