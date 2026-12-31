# Roadmap

✅ done · 🔨 working · 📋 todo · ⏸️ blocked · 🗑️ scratched

## Storage and sync

- 🔨 Nextcloud on demand, mounted on `Secondary` ([spec](specs/nextcloud-mount.md))
- 📋 Nextcloud tray icon ([spec](specs/nextcloud-tray.md))

## Open questions

- Nextcloud: what happens to the 63,407 unpacked Takeout files (42.1 GB on disk) in the old cache `/mnt/Secondary/.nextcloud-cache`? They are not on the server, the original zips are. Upload them in the background, move them to a normal folder on `Secondary`, or delete them. Don't delete the old cache before this is decided.

## By hand

- ✋ This PC: log out and in, later reboot, then open `/mnt/Secondary/Nextcloud`: proves the mount comes back by itself.

## Done
