#!/bin/sh
set -eu
umask 077
export LC_ALL=C

data_dir=${VW_DATA_DIR:-/data}
work_dir=$(mktemp -d "${VW_BACKUP_WORK_DIR:-/work}/backup.XXXXXXXX")
trap 'rm -rf -- "$work_dir"' EXIT
trap 'exit 1' HUP INT TERM

export RCLONE_CONFIG="$work_dir/rclone.conf"
cp "${VW_RCLONE_CONFIG_FILE:-/credentials/rclone.conf}" "$RCLONE_CONFIG"

remote=vaultwarden-crypt:
staging=${remote}.staging
archive_name="vw-backup-$(date -u +%Y%m%d_%H%M%S)-${POD_UID:?}.tar.gz"

test -s "$data_dir/db.sqlite3"
test -s "$data_dir/rsa_key.pem"
sqlite3 -batch -bail -readonly -cmd '.timeout 5000' "$data_dir/db.sqlite3" \
    ".backup '$work_dir/db.sqlite3'"
if [ "$(sqlite3 -batch -bail -readonly "$work_dir/db.sqlite3" 'PRAGMA integrity_check;')" != ok ]; then
    echo 'Vaultwarden backup: SQLite integrity check failed' >&2
    exit 1
fi

set -- rsa_key.pem
for entry in rsa_key.pub.pem config.json attachments sends; do
    if [ -e "$data_dir/$entry" ]; then
        set -- "$@" "$entry"
    fi
done
tar -czf "$work_dir/$archive_name" -C "$work_dir" db.sqlite3 -C "$data_dir" "$@"

rclone copyto "$work_dir/$archive_name" "$staging/$archive_name"
rclone check --download --one-way --include "/$archive_name" "$work_dir" "$staging"
rclone moveto "$staging/$archive_name" "${remote}${archive_name}"

rclone lsf --files-only "$remote" > "$work_dir/remote-files"
grep -Fxq -- "$archive_name" "$work_dir/remote-files"
sort -r "$work_dir/remote-files" > "$work_dir/remote-sorted"
awk '/^vw-backup-[0-9]{8}_[0-9]{6}-[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.tar\.gz$/ && ++n > 4' \
    "$work_dir/remote-sorted" > "$work_dir/expired"
while IFS= read -r expired; do
    rclone deletefile "${remote}${expired}"
done < "$work_dir/expired"

printf 'Vaultwarden backup verified and saved: %s\n' "$archive_name"
