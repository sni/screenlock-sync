#!/bin/sh
set -eu

user=${1:?Usage: unlock.sh DESKTOP_USER [lock|unlock]}
action=${SSH_ORIGINAL_COMMAND-${2-unlock}}
case "$action" in lock|unlock) ;; *) exit 1 ;; esac
session=$(loginctl show-seat seat0 -p ActiveSession --value)
case "$session" in ''|*[!a-zA-Z0-9]*) exit 1 ;; esac

property() {
    loginctl show-session "$session" -p "$1" --value
}

[ "$(property Name)" = "$user" ] || exit 1
[ "$(property Class)" = user ] || exit 1
case "$(property Type)" in x11|wayland) ;; *) exit 1 ;; esac
[ "$(property Active)" = yes ] || exit 1

loginctl "$action-session" "$session"

hook="$HOME/bin/.unlock-post.sh"
if [ "$action" = unlock ] && [ -x "$hook" ]; then
    exec "$hook"
fi
