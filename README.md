# screenlock-sync

Mirror macOS lock and unlock events to Linux over SSH. `loginctl` targets
the configured user's active X11 or Wayland session on `seat0`.

## Linux

Use the desktop account (`alice`) for SSH. `logind` lets users lock and
unlock their own sessions without root.

```sh
install -Dm755 linux/unlock.sh ~/.local/bin/screenlock-sync
```

`/home/alice/.ssh/authorized_keys`:

```text
restrict,command="/home/alice/.local/bin/screenlock-sync alice" ssh-ed25519 AAAA... screenlock-sync
```

Anyone with this key can unlock the session independently of the Mac.

## macOS

Set the SSH alias and local IPv4 address in [`macos/unlock.sh`](macos/unlock.sh):

```sh
LINUX_HOST="linux"
MAC_IP="192.168.1.42"
```

Both actions require an exact `MAC_IP` match on a local interface.
An empty value disables both.

Install the LaunchAgent as the desktop user (requires Xcode Command Line Tools):

```sh
./macos/install.sh
```

The listener runs `macos/lock.sh` and `macos/unlock.sh` from this checkout.
Reinstall if you move it or edit `listener.swift`.

Log: `~/Library/Logs/local.screenlock-sync.log`

## Remove the listener

```sh
launchctl bootout "gui/$(id -u)/local.screenlock-sync"
rm ~/Library/LaunchAgents/local.screenlock-sync.plist
rm "$HOME/Library/Application Support/screenlock-sync/listener"
```

Remove the dedicated key line from `~/.ssh/authorized_keys` on Linux.
