#!/bin/bash
# Download the bot's live state (vocab, notes, progress notes, last explained page, lessons) so a Claude Code / other tutor
# session can read exactly what the Telegram bot knows. Files land in ./nextcloud-state/ (git-ignored).
# Needs:  NC_URL=https://cloud.example.com   NC_USER=bishu   NC_APP_PASSWORD=<app password>
set -euo pipefail
: "${NC_URL:?set NC_URL}" "${NC_USER:?set NC_USER}" "${NC_APP_PASSWORD:?set NC_APP_PASSWORD}"
cd "$(dirname "$0")"
BASE="${NC_URL%/}/remote.php/dav/files/$NC_USER/FinnishBot"
mkdir -p nextcloud-state/meta nextcloud-state/lessons
for f in vocab.json notes.json meta/progress-notes.md meta/last-page.md meta/session-log.md; do
  code=$(curl -sS -o "nextcloud-state/$f" -w '%{http_code}' -u "$NC_USER:$NC_APP_PASSWORD" "$BASE/$f"); echo "GET $f -> $code"
  [ "$code" = 200 ] || rm -f "nextcloud-state/$f"
done
today=$(date +%F)
curl -sS -f -o "nextcloud-state/lessons/$today.md" -u "$NC_USER:$NC_APP_PASSWORD" "$BASE/lessons/$today.md" && echo "GET lessons/$today.md" || true
echo "Done. Tell the tutor session to read nextcloud-state/ (then edit meta/progress-notes.md in nextcloud/meta/ and run nextcloud_upload.sh to push it back)."
