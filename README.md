# screenlock-sync

Mirror macOS lock and unlock events to Linux over SSH. `loginctl` targets
the configured user's active X11 or Wayland session on `seat0`.

## Linux

Clone the repo as the desktop account (`alice`). The Mac runs the scripts
directly from the clone, so the checkout path must match `TARGET_PATH` in
the Mac's `~/.screenlock-sync`.

```sh
git clone <repo> ~/.screenlock-sync
```

SSH login with the Mac's key must already work; `logind` lets users lock and
unlock their own sessions without root. Anyone with that key can unlock the
session independently of the Mac.

## macOS

Create a config file `~/.screenlock-sync` in your home folder:

```sh
LINUX_HOST="linux"
MAC_IP="192.168.1.42"
TARGET_USER="alice"
TARGET_PATH="/home/alice/.screenlock-sync"
```

`TARGET_PATH` is the checkout on the Linux box; the lock/unlock scripts run
`$TARGET_PATH/linux/<action>.sh` there over SSH.

Without the file, the defaults in [`macos/unlock.sh`](macos/unlock.sh) apply.

Both actions require an exact `MAC_IP` match on a local interface.
An empty value disables both.

Install the LaunchAgent as the desktop user (requires Xcode Command Line Tools):

```sh
./macos/install.sh
```

The listener runs `macos/lock.sh` and `macos/unlock.sh` from this checkout.
Reinstall if you move it or edit `listener.swift`.

Log: `~/Library/Logs/local.screenlock-sync.log`

## Remove

On the Mac, boot the listener out and delete its pieces plus the config:

```sh
launchctl bootout "gui/$(id -u)/local.screenlock-sync"
rm ~/Library/LaunchAgents/local.screenlock-sync.plist
rm "$HOME/Library/Application Support/screenlock-sync/listener"
rm ~/.screenlock-sync
```

On Linux, delete the clone:

```sh
rm -rf ~/.screenlock-sync
```
