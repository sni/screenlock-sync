#!/bin/sh
set -eu

cd "$(dirname "$0")"
label=local.screenlock-sync
dir="$HOME/Library/Application Support/screenlock-sync"
plist="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"

mkdir -p "$dir" "$HOME/Library/LaunchAgents"
xcrun swiftc listener.swift -o "$dir/listener.new"
launchctl bootout "$domain/$label" 2>/dev/null || true
mv "$dir/listener.new" "$dir/listener"

plutil -create xml1 "$plist"
plutil -insert Label -string "$label" "$plist"
plutil -insert ProgramArguments -array "$plist"
plutil -insert ProgramArguments.0 -string "$dir/listener" "$plist"
plutil -insert ProgramArguments.1 -string "$PWD" "$plist"
plutil -insert KeepAlive -bool true "$plist"
plutil -insert StandardErrorPath -string "$HOME/Library/Logs/$label.log" "$plist"
launchctl bootstrap "$domain" "$plist"
