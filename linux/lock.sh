#!/bin/sh
exec "$(dirname "$0")/unlock.sh" "${1:?Usage: lock.sh DESKTOP_USER}" lock
