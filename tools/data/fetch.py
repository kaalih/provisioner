#!/usr/bin/env python3
"""Download the newest ForeverDB release and report what changed.

  python3 tools/data/fetch.py      # writes tools/data/cache/forever.json.gz

Prints the data hash and build of the download next to the ones the
committed snapshot was made from, so a run can tell whether to regenerate.
ForeverDB: https://github.com/foreverfraddons/forever-db (GPL-3.0).
"""

import gzip
import json
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
CACHE = HERE / "cache" / "forever.json.gz"
SNAPSHOT = HERE / "snapshot.json"
URL = "https://github.com/foreverfraddons/forever-db/releases/download/latest/forever.json.gz"


def main():
    CACHE.parent.mkdir(exist_ok=True)
    with urllib.request.urlopen(URL, timeout=300) as response, open(CACHE, "wb") as out:
        while chunk := response.read(1 << 20):
            out.write(chunk)
    with gzip.open(CACHE, "rt", encoding="utf-8") as f:
        meta = json.load(f).get("meta", {})
    old = json.loads(SNAPSHOT.read_text(encoding="utf-8")).get("meta", {}) if SNAPSHOT.exists() else {}
    print("downloaded: hash %s, build %s" % (meta.get("hash"), meta.get("build")))
    print("snapshot:   hash %s, build %s" % (old.get("hash"), old.get("build")))
    print("changed" if meta.get("hash") != old.get("hash") else "unchanged")
    return 0


if __name__ == "__main__":
    sys.exit(main())
