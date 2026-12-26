#!/bin/bash
systemctl cat rayan-cooling-api | grep -E 'WorkingDirectory|ExecStart' 
