"""Validate the 29-image canonical dataset against the author's labels and write outputs/manifest.csv.

Read-only with respect to data/. Exits non-zero on any discrepancy.
"""
from __future__ import annotations

import csv
import sys
from collections import Counter

from PIL import Image

from common import (ADDED_IMAGES, DATA_DIR, LABELS_CSV, MANIFEST_CSV, in_original_25, list_images, now,
                    room_type, sha256, write_json)

EXPECTED = {
    "total": 29,
    "room": {"living room": 12, "bedroom": 10, "dining room": 7},
    "size": {"Small": 17, "Medium": 8, "Large": 4},
    "lighting": {"Bright": 11, "Normal": 12, "Dim": 6},
}

problems: list[str] = []

# --- labels
with open(LABELS_CSV, newline="", encoding="utf-8") as f:
    raw = list(csv.DictReader(f))
labels = {}
for r in raw:
    fn = r["filename"].strip()
    size = r["size"].strip().capitalize()
    light = r["lighting"].strip().capitalize()
    if fn in labels:
        problems.append(f"duplicate label row: {fn}")
    if size not in EXPECTED["size"]:
        problems.append(f"bad size label {size!r} for {fn}")
    if light not in EXPECTED["lighting"]:
        problems.append(f"bad lighting label {light!r} for {fn}")
    labels[fn] = (size, light)

# --- files on disk (any extension, to catch unexpected images)
all_files = sorted(p.name for p in DATA_DIR.iterdir() if p.is_file())
images = list_images()
non_images = [f for f in all_files if f not in images]
if non_images:
    problems.append(f"non-image files in dataset dir: {non_images}")
missing = sorted(set(labels) - set(images))
unlabelled = sorted(set(images) - set(labels))
if missing:
    problems.append(f"labelled but missing on disk: {missing}")
if unlabelled:
    problems.append(f"on disk but not labelled: {unlabelled}")

# --- read each image fully, hash, record
rows = []
hashes = Counter()
for fn in images:
    p = DATA_DIR / fn
    try:
        with Image.open(p) as im:
            im.verify()
        with Image.open(p) as im:
            im.load()
            w, h, mode, fmt = im.width, im.height, im.mode, im.format
    except Exception as e:  # noqa: BLE001
        problems.append(f"unreadable: {fn}: {e}")
        continue
    digest = sha256(p)
    hashes[digest] += 1
    size, light = labels.get(fn, ("", ""))
    rows.append({
        "filename": fn, "room_type": room_type(fn), "size": size, "lighting": light,
        "width": w, "height": h, "mode": mode, "format": fmt, "bytes": p.stat().st_size,
        "sha256": digest, "in_original_25": in_original_25(fn), "added_dark_room": fn in ADDED_IMAGES,
    })
dups = [d for d, c in hashes.items() if c > 1]
if dups:
    problems.append(f"duplicate image content (sha256): {dups}")

# --- counts
counts = {
    "total": len(rows),
    "room": dict(Counter(r["room_type"] for r in rows)),
    "size": dict(Counter(r["size"] for r in rows)),
    "lighting": dict(Counter(r["lighting"] for r in rows)),
}
if counts["total"] != EXPECTED["total"]:
    problems.append(f"total {counts['total']} != 29")
for k in ("room", "size", "lighting"):
    if counts[k] != EXPECTED[k]:
        problems.append(f"{k} counts {counts[k]} != expected {EXPECTED[k]}")
if "other" in counts["room"]:
    problems.append("an image has an unrecognised room-type prefix")

orig25 = [r for r in rows if r["in_original_25"]]
counts_original_25 = {
    "total": len(orig25),
    "room": dict(Counter(r["room_type"] for r in orig25)),
    "size": dict(Counter(r["size"] for r in orig25)),
    "lighting": dict(Counter(r["lighting"] for r in orig25)),
}

MANIFEST_CSV.parent.mkdir(parents=True, exist_ok=True)
with open(MANIFEST_CSV, "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)

report = {
    "created": now(), "dataset_dir": str(DATA_DIR), "labels_file": str(LABELS_CSV),
    "manifest": str(MANIFEST_CSV), "manifest_sha256": sha256(MANIFEST_CSV),
    "counts_canonical_29": counts, "expected": EXPECTED, "counts_original_25_subset": counts_original_25,
    "added_images": sorted(ADDED_IMAGES), "problems": problems, "status": "PASS" if not problems else "FAIL",
}
write_json(MANIFEST_CSV.with_name("manifest_validation.json"), report)

for r in rows:
    print(f"{r['filename']:<20} {r['room_type']:<12} {r['size']:<7} {r['lighting']:<7} "
          f"{r['width']}x{r['height']} {r['sha256'][:12]} orig25={r['in_original_25']}")
print("\ncanonical-29 counts:", counts)
print("original-25 subset counts:", counts_original_25)
print("STATUS:", report["status"])
for p in problems:
    print("PROBLEM:", p)
sys.exit(0 if not problems else 1)
