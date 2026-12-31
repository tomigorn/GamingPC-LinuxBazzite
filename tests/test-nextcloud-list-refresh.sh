#!/usr/bin/env bash
# Offline: fake status page and fake rclone.
set -euo pipefail
script=$(dirname "$(realpath "$0")")/../config/home/bazzite/.local/bin/nextcloud-list-refresh
t=$(mktemp -d); trap 'rm -r "$t"' EXIT
mkdir "$t/nextcloud-mount"
python3 -c 'import socket,sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' "$t/nextcloud-mount/rc.sock"
printf '#!/bin/sh\necho x >> %s/calls\ncat %s/answer\n' "$t" "$t" > "$t/rclone"; chmod +x "$t/rclone"
echo '{"result": {"": "OK"}}' > "$t/answer"; : > "$t/calls"
run() { XDG_RUNTIME_DIR=$t STATUS_URL=file://$t/status RCLONE=$t/rclone bash "$script" 2>/dev/null; }
check() { [[ $(wc -l < "$t/calls") == "$2" ]] && echo "ok: $1" || { echo "FAIL: $1"; exit 1; }; }
run; check 'no status page: nothing' 0
echo '{"up": false, "waited_seconds": null}' > "$t/status"; run; check 'asleep: nothing' 0
echo '{"up": true, "waited_seconds": null}' > "$t/status"; run; check 'awake: one refresh' 1
run; check 'still awake: no second refresh' 1
touch -d '-61 minutes' "$t/nextcloud-mount/refreshed"; run; check 'after an hour: again' 2
echo '{"up": false}' > "$t/status"; run; echo '{"up": true}' > "$t/status"; run; check 'new wake: again' 3
rm "$t/nextcloud-mount/refreshed"; echo '{"result": {"": "error"}}' > "$t/answer"
! run || { echo 'FAIL: error not reported'; exit 1; }; [[ ! -e $t/nextcloud-mount/refreshed ]]; check 'failed refresh is retried' 4
