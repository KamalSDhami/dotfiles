#!/usr/bin/env python3
"""Print Vicinae's clipboard history as JSON. Read-only, never writes to Vicinae's data."""
import json
import os
import re
import sqlite3
from urllib.parse import quote, unquote

ROOT = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"), "vicinae")
DB = os.path.join(ROOT, "clipboard.db")
DATA = os.path.join(ROOT, "clipboard-data")
LIMIT = 500
TEXT_BYTES = 4000
SECRET_MIMES = ("x-kde-passwordManagerHint", "vicinae/concealed")
KINDS = {1: "text", 2: "link", 3: "image", 4: "file"}
IMAGE_EXT = (".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".svg")

QUERY = """
select s.id, s.kind, s.preferred_mime_type, s.source, s.updated_at, s.pinned_at, s.keywords,
       o.id, o.encryption_type, o.text_preview
from selection s
join data_offer o on o.selection_id = s.id and o.mime_type = s.preferred_mime_type
where not exists (select 1 from data_offer h where h.selection_id = s.id and h.mime_type in (?, ?))
group by s.id
order by s.pinned_at desc, s.updated_at desc
limit ?
"""


def entry(row):
    sid, kind, mime, source, updated, pinned, keywords, offer, _, preview = row
    path = os.path.join(DATA, offer)
    if os.path.basename(offer) != offer or not os.path.isfile(path):
        return None
    item = {
        "id": sid,
        "kind": KINDS.get(kind, "text"),
        "mime": mime,
        "path": path,
        "source": (source or "").removesuffix(".desktop"),
        "time": updated,
        "pinned": pinned is not None,
        "keywords": keywords or "",
        "text": "",
        "thumb": "",
        "size": "",
    }
    if mime.startswith("image/"):
        item["kind"] = "image"
        item["thumb"] = path
        dims = re.search(r"(\d+)x(\d+)", preview or "")
        if dims:
            item["size"] = f"{dims[1]} × {dims[2]}"
        return item
    with open(path, "rb") as f:
        text = f.read(TEXT_BYTES).decode("utf-8", "replace")
    if item["kind"] == "file":
        names = [unquote(u.strip()).removeprefix("file://") for u in text.splitlines() if u.strip() and not u.startswith("#")]
        if len(names) == 1 and names[0].lower().endswith(IMAGE_EXT) and os.path.isfile(names[0]):
            item["thumb"] = names[0]
        item["text"] = "\n".join(os.path.basename(n.rstrip("/")) or n for n in names)
    else:
        item["text"] = text.strip()
    return item


def main():
    out = {"items": [], "encrypted": 0, "error": ""}
    try:
        db = sqlite3.connect(f"file:{quote(DB)}?mode=ro", uri=True, timeout=2)
        rows = db.execute(QUERY, (*SECRET_MIMES, LIMIT)).fetchall()
        db.close()
        for row in rows:
            if row[8]:
                out["encrypted"] += 1
                continue
            item = entry(row)
            if item:
                out["items"].append(item)
    except (sqlite3.Error, OSError) as e:
        out["error"] = str(e)
    print(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
