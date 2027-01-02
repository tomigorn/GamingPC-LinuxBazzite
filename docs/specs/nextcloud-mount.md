# Nextcloud on demand

Status: 🔨 running against the real Nextcloud. Mount after a reboot checked 2027-01-01. NAS sleep and cold start checked 2027-01-02. Open: PC restart while the NAS is asleep.

## What it does

- The self-hosted Nextcloud shows up as a normal folder, `/mnt/Secondary/Nextcloud`, mounted at login.
- Nothing is copied up front. A file is downloaded when it is opened and stays cached on this PC.
- The NAS sleeps when idle. Mounting and browsing the list don't wake it, opening a file that isn't downloaded yet does (~2 min). Exception: after a PC restart the list is empty until the NAS has been awake, so the first open of the folder wakes it.
- The list refreshes within a minute of the NAS waking, then hourly while it is awake. In between no requests are sent, so the NAS can go back to sleep.

## How

| Part | Choice |
|---|---|
| Tool | `rclone mount` over WebDAV, from Homebrew |
| Start | systemd user service, `Type=notify` |
| Mount point | `/mnt/Secondary/Nextcloud` |
| Cache | `~/.cache/nextcloud`, max 50 GB on disk, files unused for 30 days are dropped |
| Login | Nextcloud app password in `~/.config/rclone/rclone.conf` (`0600`, not in this repo) |
| Key options | `--vfs-cache-mode full`, `--low-level-retries 200` (waits out the boot), `--dir-cache-time 8760h` (keeps the list), `--disable About` (free-space checks never reach the NAS) |
| List refresh | user timer, every minute: asks the wake service on fastpi whether the NAS is up (never wakes it), then `rclone rc vfs/refresh` |

Not chosen: the desktop client (polls every 30 s, keeps the NAS awake) and WebDAV in Dolphin (no file cache).

## Limits

- After a PC restart even cached files need the NAS awake once.
- Dolphin thumbnails download every previewable file in the opened folder (2026-12-31: 9 of 9 files), which also wakes the NAS.
- After a restart with files still waiting to be uploaded, the folder only appears once each of them has been checked: hours with 63,000 small files (2026-12-31). Unpack big archives elsewhere and copy the result in portions.
- Large copies sit in the cache on the Linux drive until uploaded, also above the 50 GB limit.
- Shutting down during an upload leaves its parts on the server. The NAS ignores them after an hour (its idle check, since 2027-01-01) and Nextcloud's daily cleanup removes them.
- While the NAS boots, the window looks stuck for up to ~2 min.
- Changes made elsewhere show up after the next list refresh. Until then a file changed elsewhere can open cut off; don't save it in that state.
- The same file edited here and elsewhere: the last save wins, older versions are in Nextcloud's version history.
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
| Mount and free-space check | no request sent |
| List refresh, then server off | never-opened folders still listed |
| Real Nextcloud: list, upload, delete, refresh | works |
| Service restart, crash, restart while the folder is in use | mounted again |
| Real NAS, mount running and unused (2027-01-02) | asleep after about 15 min idle, still asleep 80 min later |
| NAS asleep: listing 67,068 files, `df`, `stat` | NAS stays asleep |
| NAS asleep: opening a 3 MB photo that is not downloaded | NAS wakes, photo opens after 108 s with the right checksum |

## Done-list

1. After login the folder is mounted and the NAS is still asleep.
2. Opening the folder in Dolphin right after a PC restart wakes the NAS and lists the files without an error; later the list shows with the NAS asleep.
3. A file opened there appears in the cache; one saved there appears in the web UI.
4. With the folder closed, the NAS goes to sleep by itself. In particular: free-space checks and the file indexer don't wake it.
5. Still works after a logout/login and a reboot.
6. Unit file copied to `config/`, [Storage and sync](../08-storage-sync.md) covers status and removal.

## Decisions

- 2026-12-31: no permanent offline copy; files are downloaded as they are used.
- 2026-12-31: starting the PC does not wake the NAS.
- 2026-12-31: the file list stays visible with the NAS asleep; empty after a PC restart is fine. Nextcloud's virtual files (list survives a restart) are experimental on Linux and need the polling client.
- 2026-12-31: cache moved from `Secondary` to the Linux drive: NTFS refuses names ending in a space or dot. No start time limit for the mount: the default 45 s killed it in a loop.
- 2026-12-31: Dolphin thumbnails stay on, although they download files: the whole Nextcloud is only 4.6 GB on the server.
