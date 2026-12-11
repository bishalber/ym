#!/usr/bin/env python3
"""Build the flashcards page (build/kortit.html) from vocab.json.
Source: nextcloud-state/vocab.json (the bot's live words, from ./nextcloud_pull.sh) if present, else the seed nextcloud/vocab.json.
Publish the result as the Claude artifact, or let the n8n 'Cards page' workflow serve it live from Nextcloud."""
import json, sys
from pathlib import Path
ROOT = Path(__file__).parent
src = Path(sys.argv[1]) if len(sys.argv) > 1 else next(p for p in (ROOT / "nextcloud-state" / "vocab.json", ROOT / "nextcloud" / "vocab.json") if p.exists())
words = json.loads(src.read_text(encoding="utf-8")).get("words", {}).values()
cards = [{"id": w["fi"].lower(), "fi": w["fi"], "ar": w.get("ar", ""), "en": w.get("en", ""), "deck": w.get("chapter") or "أخرى",
          "ex": w.get("example", ""), "mn": w.get("mnemonic", "")} for w in words]
html = (ROOT / "src" / "cards_tpl.html").read_text(encoding="utf-8").replace("__DATA__", json.dumps(cards, ensure_ascii=False).replace("</", "<\\/"))
out = ROOT / "build" / "kortit.html"
out.parent.mkdir(exist_ok=True)
out.write_text(html, encoding="utf-8")
print(f"{len(cards)} cards from {src} -> {out}")
