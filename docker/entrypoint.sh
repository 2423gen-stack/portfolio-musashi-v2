#!/bin/sh
set -e
rm -f /var/run/fcgiwrap.socket
spawn-fcgi -u nginx -g nginx -s /var/run/fcgiwrap.socket -M 666 -- /usr/bin/fcgiwrap -c 2
exec nginx -g "daemon off;"
