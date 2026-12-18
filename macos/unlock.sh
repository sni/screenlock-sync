#!/bin/sh
set -eu

LINUX_HOST="linux"
MAC_IP="" # Required local IPv4 address. Leave empty to disable both actions.

action=${1-unlock}
case "$action" in lock|unlock) ;; *) exit 1 ;; esac
[ -n "$MAC_IP" ] || exit 0
interfaces=$(/sbin/ifconfig -a)
printf '%s\n' "$interfaces" | awk -v ip="$MAC_IP" '
    $1 == "inet" && $2 == ip { found = 1 }
    END { exit !found }
' || exit 0

exec /usr/bin/ssh -nT \
    -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=5 \
    "$LINUX_HOST" "$action"
