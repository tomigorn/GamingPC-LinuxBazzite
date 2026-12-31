# Nextcloud tray icon

Status: 📋 OK given, built after the mount's cache has moved. Belongs to the [Nextcloud mount](nextcloud-mount.md), same style as the OneDrive tray.

## States

| Icon state | Shown when | Text, e.g. |
|---|---|---|
| Up to date | NAS awake, nothing waiting | `Up to date, NAS awake` |
| Uploading | files are being sent | `Uploading 3 files, 12 GB left to upload, 57 MB/s` |
| Asleep | NAS off, nothing waiting | `NAS asleep, nothing waiting` |
| Waiting | NAS off, files not uploaded yet | `2 files waiting for the NAS` |
| Starting | NAS is booting | `NAS starting, 45 s` |
| Problem | mount not running, or an upload failed 3 times | `Upload failing: photo.zip` |
| Unknown | fastpi not reachable | `NAS state unknown` |

"Up to date" means: everything saved on this PC is on the server. Changes from other devices are as fresh as "List refreshed".

## Menu

- State, list refreshed at, cache size on disk and number of files
- Waiting files (first 5, with progress)
- Open the folder · Wake the NAS · Refresh the list · Show log
- Disconnect / Connect · Quit

One notification per problem, and one when a long upload has finished.

## How

- Rust program, autostart at login.
- Reads only the mount's local control socket, the wake service's status on fastpi and `systemctl --user`. None of them wakes the NAS; only the menu entry "Wake the NAS" does. "Refresh the list" is greyed out while it sleeps.
- Disconnect is greyed out while files wait to be uploaded.

## Not included

- A "downloaded" mark on each file in Dolphin: needs a separate Dolphin plugin (C++).

## Done-list

1. Each state shows the right icon and text, tested with recorded answers; asleep, starting, up to date and uploading also seen for real.
2. The NAS falls asleep with the tray running.
3. A failing upload shows as a problem within a few minutes (the zip block of 2026-12-31 went unnoticed).
4. Every menu entry works; it starts after login.
5. Docs and `config/` copy updated.

## Decisions

- 2026-12-31: built as written, without the per-file mark in Dolphin.
