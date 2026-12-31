# Nextcloud on demand

Status: 📋 spec, waiting for OK. Nothing is installed yet.

## What it does

- The self-hosted Nextcloud shows up as a normal folder, `/mnt/Secondary/Nextcloud`, mounted at login.
- Nothing is copied up front. A file is downloaded when it is opened and stays cached on `Secondary`.
- The NAS sleeps when idle. Mounting must not wake it, opening the folder does. The first open waits for the boot (~2 min), then shows the files.
- With the folder unused, no requests are sent and the NAS goes back to sleep.

## How

| Part | Choice |
|---|---|
| Tool | `rclone mount` over WebDAV, from Homebrew |
| Start | systemd user service, `Type=notify` |
| Mount point | `/mnt/Secondary/Nextcloud` |
| Cache | `/mnt/Secondary/.nextcloud-cache`, max 50 GB on disk, files unused for 30 days are dropped |
| Login | Nextcloud app password in `~/.config/rclone/rclone.conf` (`0600`, not in this repo) |
| Key options | `--vfs-cache-mode full`, `--low-level-retries 200` (waits out the boot), `--dir-cache-time 5m` |

Not chosen: the desktop client (polls every 30 s, keeps the NAS awake) and WebDAV in Dolphin (no file cache on `Secondary`).

## Limits

- NAS off: a folder listing is only kept for 5 minutes. After that, or after a reboot, even cached files need the NAS awake.
- While the NAS boots, the window looks stuck for up to ~2 min.
- Changes made elsewhere show up after up to 5 min.
- A file saved while the NAS is off is kept in the cache and uploaded once it is up.

## Tested before the build (2026-12-31, rclone 1.76.1, local test server)

| Check | Result |
|---|---|
| Mount while the server answers 503 (booting) | mounts |
| First open during a simulated 110 s boot | waits 112 s, then lists |
| Cached file while the server is down, listing still cached | opens at once |
| Same after a remount | fails until the server is back |
| File written while the server is down | uploaded when it is back |
| Mount point and cache on NTFS (`ntfs3`) | works |

## Done-list

1. After login the folder is mounted and the NAS is still asleep.
2. Opening the folder in Dolphin wakes the NAS and lists the files without an error.
3. A file opened there appears in the cache; one saved there appears in the web UI.
4. With the folder closed, the NAS goes to sleep by itself. In particular: free-space checks, thumbnails and the file indexer don't wake it.
5. Still works after a logout/login and a reboot.
6. Unit file copied to `config/`, [Storage and sync](../08-storage-sync.md) covers status and removal.

## Decisions

- 2026-12-31: no permanent offline copy; files are downloaded as they are used.
- 2026-12-31: opening the folder wakes the NAS, starting the PC does not.
