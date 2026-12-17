#!/usr/bin/env python3
"""Split and reassemble ISO files, checking the SHA256 of each part and final image."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil

PART_SIZE = 1900 * 1024**2
CHUNK = 4 * 1024**2

def digest(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def split(image, output, part_size=PART_SIZE):
    if not 0 < part_size <= PART_SIZE or not re.fullmatch(r"[A-Za-z0-9._-]+\.iso", image.name):
        raise ValueError("Invalid image name or part size")
    output.mkdir(parents=True, exist_ok=True)
    parts = []
    with image.open("rb") as source:
        while block := source.read(min(CHUNK, part_size)):
            p = output / f"{image.name}.part{len(parts):03d}"
            remaining = part_size
            with p.open("xb") as target:
                while block:
                    target.write(block)
                    remaining -= len(block)
                    if not remaining:
                        break
                    block = source.read(min(CHUNK, remaining))
            parts.append({"name": p.name, "size": p.stat().st_size, "sha256": digest(p)})
    if not parts:
        raise ValueError("Empty ISO")
    manifest = {"schema": 1, "name": image.name, "size": image.stat().st_size,
                "sha256": digest(image), "parts": parts}
    with (output / (image.name + ".json")).open("x") as f:
        json.dump(manifest, f, indent=2)
        f.write("\n")

def join(manifest_path):
    manifest = json.loads(manifest_path.read_text())
    name = manifest["name"]
    if manifest["schema"] != 1 or not re.fullmatch(r"[A-Za-z0-9._-]+\.iso", name) or not manifest["parts"]:
        raise ValueError("Invalid manifest")
    out = manifest_path.parent / name
    tmp = out.with_suffix(".iso.partial")
    if out.exists():
        raise FileExistsError(out)
    created = False
    try:
        with tmp.open("xb") as target:
            created = True
            for i, part in enumerate(manifest["parts"]):
                expected_name = f"{name}.part{i:03d}"
                if part["name"] != expected_name:
                    raise ValueError("Unexpected part sequence")
                p = manifest_path.parent / expected_name
                if p.stat().st_size != part["size"] or digest(p) != part["sha256"]:
                    raise ValueError(f"Invalid part {p}")
                with p.open("rb") as source:
                    shutil.copyfileobj(source, target, CHUNK)
        if tmp.stat().st_size != manifest["size"] or digest(tmp) != manifest["sha256"]:
            raise ValueError("ISO checksum mismatch")
        tmp.rename(out)
    except Exception:
        if created:
            tmp.unlink(missing_ok=True)
        raise
    print(f"Verified {out}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    s = sub.add_parser("split")
    s.add_argument("image", type=Path)
    s.add_argument("output", type=Path)
    j = sub.add_parser("join")
    j.add_argument("manifest", type=Path)
    args = parser.parse_args()
    if args.action == "split":
        split(args.image, args.output)
    else:
        join(args.manifest)

