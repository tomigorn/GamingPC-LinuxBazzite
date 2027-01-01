# Roadmap

✅ done · 🔨 working · 📋 todo · ⏸️ blocked · 🗑️ scratched

## Storage and sync

- 🔨 Nextcloud on demand, mounted on `Secondary` ([spec](specs/nextcloud-mount.md))
- 📋 Nextcloud tray icon ([spec](specs/nextcloud-tray.md))

## Open questions

- Nextcloud: remove the two aborted uploads of 2026-12-31 (287 MB on the NAS SSD) by hand? They keep the NAS awake; otherwise Nextcloud's own cleanup removes them later.
- Nextcloud: what happens to the 63,407 unpacked Takeout files (42.1 GB on disk) in the old cache `/mnt/Secondary/.nextcloud-cache`? They are not on the server, the original zips are. Upload them in the background, move them to a normal folder on `Secondary`, or delete them. Don't delete the old cache before this is decided.

## By hand

None.

## Done
