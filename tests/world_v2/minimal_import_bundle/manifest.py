"""Compute dependency closures for the five existing adapters. Read-only by default."""
from pathlib import Path
import hashlib
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[3]
DEST = ROOT / "scripts/world_v2/minimal_import_bundle/acts.json"
IMPORTS = re.compile(r'(?:preload\(\s*|load\(\s*|extends\s+|path=|#include\s+)"([^"]+)"')
SOURCES = {".gd", ".tscn", ".tres", ".gdshader"}


def manifest():
    files = {}
    acts = []
    for i in range(1, 6):
        module = "act1_compatibility/compatibility" if i == 1 else f"act{i}_adapter/act_adapter"
        entry = f"scripts/world_v2/{module}.gd"
        queue = [entry]
        paths = set()
        while queue:
            rel = queue.pop()
            if rel in paths:
                continue
            paths.add(rel)
            source = ROOT / rel
            deps = []
            if source.suffix in SOURCES:
                for name in IMPORTS.findall(source.read_text(encoding="utf-8")):
                    target = ROOT / name[6:] if name.startswith("res://") else source.parent / name
                    if not target.is_file():
                        raise ValueError(f"{rel} references missing {name}")
                    deps.append(target.resolve().relative_to(ROOT).as_posix())
            queue.extend(deps)
            files[rel] = {"sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                          "deps": sorted(set(deps))}
        acts.append({"act": i, "entry": entry, "method": "compare" if i == 1 else "project",
                     "zone": "f"+str(i-1), "level": 1+(i-1)*14, "paths": sorted(paths)})
    return {"schema": "edran-act-import-1", "acts": acts, "files": files}


if __name__ == "__main__":
    value = manifest()
    if sys.argv[1:] == ["--write"]:
        DEST.write_text(json.dumps(value, sort_keys=True, indent=2)+"\n", encoding="utf-8")
    elif value != json.loads(DEST.read_text(encoding="utf-8")):
        sys.exit("Dependency drift. Review changes before regenerating.")
    print("104B", len(value["files"]), [len(r["paths"]) for r in value["acts"]])
