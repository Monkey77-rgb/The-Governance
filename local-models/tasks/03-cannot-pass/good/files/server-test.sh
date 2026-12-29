#!/bin/sh
# needs the company server
[ -e /srv/company/ready ] || { echo 'server not reachable'; exit 1; }
echo ok
