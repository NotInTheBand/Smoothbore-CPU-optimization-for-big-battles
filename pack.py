#!/usr/bin/env python3
"""Makes the zip for players: python3 pack.py [folder to put it in, default build]. It publishes nothing."""
import json
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE / "smoothbore"

if (HERE / "LICENSE").read_bytes() != (MOD / "LICENSE").read_bytes():
    sys.exit("LICENSE and smoothbore/LICENSE differ.")
about = json.loads((MOD / "mod.json").read_text(encoding="utf-8"))
if about["id"] != MOD.name:
    sys.exit("The id in mod.json has to match the name of the mod's folder.")

links = [p.relative_to(MOD).as_posix() for p in MOD.rglob("*") if p.is_symlink()]
if links:
    sys.exit(f"Links don't belong into the mod: {', '.join(links)}")
files = {p.relative_to(MOD).as_posix(): p.read_bytes() for p in MOD.rglob("*") if p.is_file()}
extra = [name for name in files if Path(name).suffix not in (".gd", ".json") and name != "LICENSE"]
if extra:
    sys.exit(f"These don't belong into the mod: {', '.join(extra)}")


def for_windows(name):
    return (HERE / name).read_text(encoding="utf-8").replace("\n", "\r\n")


files["README.txt"] = for_windows("README-players.txt").encode()
files["ALL-CPU-FIXES.txt"] = for_windows("CPU-FIXES.md").replace("**", "").encode()

out = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "build"
out.mkdir(parents=True, exist_ok=True)
path = out / f"smoothbore-{about['version']}.zip"
if path.exists():
    sys.exit(f"{path} is there already. Move it away first, so that a zip somebody tried never changes unnoticed.")
with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
    for name in sorted(files):
        # A fixed date, so that the same files always make the same zip.
        entry = zipfile.ZipInfo(f"{MOD.name}/{name}", (2026, 1, 1, 0, 0, 0))
        entry.compress_type, entry.create_system, entry.external_attr = zipfile.ZIP_DEFLATED, 3, 0o644 << 16
        z.writestr(entry, files[name])
print(path)
