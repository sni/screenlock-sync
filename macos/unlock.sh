#!/bin/sh
set -eu

# create a ~/.screenlock-sync looking like:
#
# LINUX_HOST="linux-host.example"
# MAC_IP="10.0.1.42"
# TARGET_USER="alice"
# TARGET_PATH="/home/alias/projects/screenlock-sync/"
#


echo "[$(date)] ******************"
echo "[$(date)] $0 $*"
LINUX_HOST="linux"
MAC_IP="" # Required local IPv4 address. Leave empty to disable both actions.
TARGET_PATH="/home/alice/.screenlock-sync/"
TARGET_USER="alice"
action=${1-unlock}

if [ ! -e ~/.screenlock-sync ]; then
    echo "ERROR: you must create a ~/.screenlock-sync file. See README.md"
    exit 1
fi

. ~/.screenlock-sync

CMD="$TARGET_PATH/linux/$action.sh $TARGET_USER $action"
# command for debugging
#CMD="SYSTEMD_LOG_LEVEL=debug bash -x $TARGET_PATH/linux/$action.sh $TARGET_USER $action"

case "$action" in lock|unlock) ;; *) exit 1 ;; esac
[ -n "$MAC_IP" ] || exit 0
interfaces=$(/sbin/ifconfig -a)
printf '%s\n' "$interfaces" | awk -v ip="$MAC_IP" '
    $1 == "inet" && $2 == ip { found = 1 }
    END { exit !found }
' || exit 0

exec /usr/bin/ssh -nT \
    -o ClearAllForwardings=yes \
    -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=5 \
    "$LINUX_HOST" "$CMD"
