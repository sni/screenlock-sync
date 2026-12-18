# screenlock-sync

This tool mirrors macOS lock and unlock events to Linux over SSH.
`loginctl` targets the configured user's active X11 or Wayland session on
`seat0`.

![macOS checks MAC_IP before sending a lock or unlock command over SSH. Linux verifies the active desktop session before running loginctl.](architecture.svg)

## Installation

Installation requires this repository checked out on Linux and Mac.

## Linux

Clone the repo as the desktop account (`alice`).

```sh
git clone https://github.com/sni/screenlock-sync.git ~/.screenlock-sync
```

The Mac runs the scripts directly from the clone. The checkout path must
match the value of `TARGET_PATH` in the Mac's `~/.screenlock-sync` file.

SSH login with the Mac's key must already work. `logind` lets users lock and
unlock their own sessions without root.

## macOS

Create a config file `~/.screenlock-sync` in your home folder:

```sh
LINUX_HOST="linux"
MAC_IP="192.168.1.42"
TARGET_USER="alice"
TARGET_PATH="/home/alice/.screenlock-sync"
```

`TARGET_PATH` is the path of the checkout on the Linux box. The scripts run
`$TARGET_PATH/linux/<action>.sh` there over SSH.

Both actions require `MAC_IP` to match a local interface exactly. An empty
value disables both actions.

You need the Xcode Command Line Tools. Install the LaunchAgent as the
desktop user:

```sh
git clone https://github.com/sni/screenlock-sync.git ~/.screenlock-sync
```

```sh
cd ~/.screenlock-sync
./macos/install.sh
```

The listener runs `macos/lock.sh` and `macos/unlock.sh` from this checkout.
Reinstall if you move it or edit `listener.swift`.

The log file is `~/Library/Logs/local.screenlock-sync.log`.

## Remove

On the Mac, remove the listener and the config file:

```sh
launchctl bootout "gui/$(id -u)/local.screenlock-sync"
rm ~/Library/LaunchAgents/local.screenlock-sync.plist
rm "$HOME/Library/Application Support/screenlock-sync/listener"
rm ~/.screenlock-sync
```

On Mac and Linux, remove the clone:

```sh
rm -rf ~/.screenlock-sync
```
