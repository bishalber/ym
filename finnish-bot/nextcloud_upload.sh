#!/bin/bash
# One-time transfer of the teacher's lessons, skill, prompt and metadata into Nextcloud (WebDAV).
# Needs:  NC_URL=https://cloud.example.com   NC_USER=bishu   NC_APP_PASSWORD=<Nextcloud app password>
# Create the app password in Nextcloud: Settings > Security > Devices & sessions. Never reuse your login password.
# vocab.json / notes.json hold your live progress, so they are MERGED, never overwritten: words or notes that are not
# there yet are added, existing words keep their Leitner box and due date. FORCE=1 overwrites them instead.
set -euo pipefail
: "${NC_URL:?set NC_URL}" "${NC_USER:?set NC_USER}" "${NC_APP_PASSWORD:?set NC_APP_PASSWORD}"
cd "$(dirname "$0")"
BASE="${NC_URL%/}/remote.php/dav/files/$NC_USER/FinnishBot"
AUTH=(-u "$NC_USER:$NC_APP_PASSWORD")
mk() { code=$(curl -sS -o /dev/null -w '%{http_code}' "${AUTH[@]}" -X MKCOL "$BASE/$1"); echo "MKCOL $1 -> $code"; }
merge() { # <local seed> <remote> : add what is missing, keep live progress
  tmp=$(mktemp); h=$(curl -sS -o "$tmp" -w '%{http_code}' "${AUTH[@]}" "$BASE/$2")
  if [ "$h" = 200 ]; then
    python3 - "$1" "$tmp" "$2" <<'PY'
import json, sys
seed, live = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
if "words" in seed:
    live.setdefault("words", {})
    new = {k: v for k, v in seed["words"].items() if k not in live["words"]}
    live["words"].update(new); print("merged", len(new), "new words into", sys.argv[3])
    upd = 0
    for k, v in seed["words"].items():
        lw = live["words"].get(k)
        if lw and v.get("example") and "\n" in v["example"] and lw.get("example") != v["example"]:
            lw["example"] = v["example"]; upd += 1   # 2-line examples (forms + sentence); Leitner progress untouched
    print("refreshed examples:", upd)
else:
    live.setdefault("notes", [])
    have = {n.get("text") for n in live["notes"]}
    new = [n for n in seed["notes"] if n.get("text") not in have]
    live["notes"].extend(new); print("merged", len(new), "new notes into", sys.argv[3])
json.dump(live, open(sys.argv[2], "w"), ensure_ascii=False, indent=1)
PY
    code=$(curl -sS -o /dev/null -w '%{http_code}' "${AUTH[@]}" -T "$tmp" "$BASE/$2"); echo "PUT  $2 (merged) -> $code"
  else
    code=$(curl -sS -o /dev/null -w '%{http_code}' "${AUTH[@]}" -T "$1" "$BASE/$2"); echo "PUT  $2 (new) -> $code"
  fi
  rm -f "$tmp"
}
put() { # <local> <remote>
  if [[ "$2" =~ ^(vocab|notes)\.json$ && "${FORCE:-0}" != 1 ]]; then merge "$1" "$2"; return; fi
  code=$(curl -sS -o /dev/null -w '%{http_code}' "${AUTH[@]}" -T "$1" "$BASE/$2"); echo "PUT  $2 -> $code"
}
mk ""; for d in lessons notes homework skill meta; do mk "$d"; done
put nextcloud/vocab.json vocab.json
put nextcloud/notes.json notes.json
put ../.claude/skills/teacher/SKILL.md skill/teacher-SKILL.md
put ../finnish-teacher-agent.md skill/finnish-teacher-agent-portable.md
put src/teacher_prompt.md skill/bot-system-prompt.md
put src/facts.md meta/learner-facts.md
put nextcloud/meta/progress-notes.md meta/progress-notes.md
put nextcloud/meta/session-log.md meta/session-log.md
put nextcloud/lessons/2026-11-20-telling-time.md lessons/2026-11-20-telling-time.md
echo "Done. 201 = created, 204 = overwritten, 405 on MKCOL = folder already exists."
