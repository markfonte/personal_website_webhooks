#!/bin/bash
# Nightly backup of the data that lives only on this server: the SQLite database
# (likes, RSVP answers) and the gitignored wedding files. Keeps the newest 14.
set -Eeuo pipefail
umask 077
trap 'echo "$(date -u +%FT%TZ) FAILED at line $LINENO"' ERR

API="$HOME/personal_website/api"
DB="$API/db/var/personal_website.sqlite3"
DEST="$HOME/backups"
KEEP=14

name="website-$(date -u +%Y-%m-%d).tar.gz"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$DEST"

# .backup takes a consistent copy even while the API is writing. -readonly makes a
# wrong path fail instead of creating an empty database that would look like a backup.
sqlite3 -readonly "$DB" ".backup '$work/personal_website.sqlite3'"
[ "$(sqlite3 "$work/personal_website.sqlite3" 'PRAGMA integrity_check;')" = ok ]
[ "$(sqlite3 "$work/personal_website.sqlite3" 'SELECT count(*) FROM sqlite_master;')" -gt 0 ]

files=()
for f in wedding_content.json wedding_guests.json wedding_photos; do
	if [ -e "$API/$f" ]; then files+=("$f"); fi
done
tar -czf "$work/$name" -C "$work" personal_website.sqlite3 -C "$API" "${files[@]}"
mv "$work/$name" "$DEST/$name"

# Prune only after a good backup, so repeated failures never delete the old ones.
ls -1t "$DEST"/website-*.tar.gz | tail -n +$((KEEP + 1)) | xargs -r rm --
echo "$(date -u +%FT%TZ) ok $name $(du -h "$DEST/$name" | cut -f1)"
