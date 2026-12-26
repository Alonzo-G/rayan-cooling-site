#!/bin/bash
curl -sk https://www.rayanglb.com/contact/ | grep -oE '<script[^>]*>' | sort | uniq -c
