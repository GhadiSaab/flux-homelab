"""Add new photos and videos showing all PEOPLE together to a shared album.

Every match is handled once and remembered in STATE, so anything removed from
the album by hand stays removed. If STATE is missing, current matches are only
recorded, not added: re-sharing removed photos would be worse than a gap.
"""
import json
import os
import pathlib
import urllib.request

URL = os.environ["IMMICH_URL"].rstrip("/") + "/api"
KEY = pathlib.Path(os.environ["API_KEY_FILE"]).read_text().strip()
ALBUM = os.environ["ALBUM_ID"]
PEOPLE = os.environ["PERSON_IDS"].split(",")
STATE = pathlib.Path(os.environ["STATE_FILE"])


def call(method, path, body=None):
    request = urllib.request.Request(
        URL + path,
        method=method,
        headers={"x-api-key": KEY, "Content-Type": "application/json"},
        data=None if body is None else json.dumps(body).encode(),
    )
    with urllib.request.urlopen(request, timeout=120) as response:
        return json.load(response)


def save(ids):
    temporary = STATE.with_suffix(".tmp")
    temporary.write_text(json.dumps(sorted(ids)))
    temporary.replace(STATE)


for person in PEOPLE:  # A deleted or merged-away person fails the job visibly.
    call("GET", f"/people/{person}")
owner = call("GET", f"/albums/{ALBUM}")
owner_id = next(u["user"]["id"] for u in owner["albumUsers"] if u["role"] == "owner")

matches, cursor = set(), None
while True:
    query = {"filter": {"personIds": {"all": PEOPLE}}, "size": 1000}
    if cursor:
        query["cursor"] = cursor
    page = call("POST", "/search/metadata", query)["assets"]
    matches |= {
        a["id"]
        for a in page["items"]
        if a["visibility"] == "timeline" and not a["isTrashed"] and a["ownerId"] == owner_id
    }
    cursor = page.get("nextCursor")
    if not cursor:
        break

if not STATE.exists():
    save(matches)
    print(f"first run: recorded {len(matches)} existing matches, added nothing")
    raise SystemExit

handled = set(json.loads(STATE.read_text()))
new = sorted(matches - handled)
added = 0
for start in range(0, len(new), 500):
    batch = new[start : start + 500]
    results = call("PUT", f"/albums/{ALBUM}/assets", {"ids": batch})
    done = {r["id"] for r in results if r["success"] or r.get("error") == "duplicate"}
    added += sum(r["success"] for r in results)
    handled |= done
    save(handled)
    if len(done) != len(batch):
        raise SystemExit(f"failed to add {len(batch) - len(done)} items; will retry next run")
print(f"{len(matches)} matches, {added} added")
