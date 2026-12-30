"""Synchronise only generated viewer files. Check before replacing the bundle."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

parser = argparse.ArgumentParser()
mode = parser.add_mutually_exclusive_group(required=True)
for name in ("all", "animations", "verify", "preview","bundle-only"):
    mode.add_argument("--" + name, action="store_true")
parser.add_argument("--rig", type=Path, default=Path("../human-muscle-rig"))
parser.add_argument("--db", type=Path, default=Path("../OpenExerciseDB"))
args = parser.parse_args()
db, rig = args.db.resolve(), args.rig.resolve()
dest = Path("assets/3d")
def hashes(folder):
    return {str(f.relative_to(folder)): hashlib.sha256(f.read_bytes()).hexdigest()
            for f in folder.rglob("*") if f.is_file()}

def run(*cmd, cwd=rig):
    subprocess.run(cmd, check=True, cwd=cwd)

if args.bundle_only:
    actual = hashes(dest)
    actual.pop("checksums.json",None)
    if actual != json.loads((dest/"checksums.json").read_text()):
        sys.exit("Bundle checksum mismatch")
    print("Verified",len(actual),"bundled files")
    sys.exit(0)

sys.path.insert(0, str(db / "build"))
from build_animations import build_animations
from distribute_animations import package

run(sys.executable, "build/validate_animations.py", "--rig-dir", rig, cwd=db)
if args.all or args.preview:
    run("node", "tools/viewer-assets.mjs", "--publish")
    run("node_modules/.bin/vite", "build", cwd=rig / "viewer")

with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
    root = Path(tmp)
    stage = root / "3d"
    if args.all or args.preview:
        shutil.copytree(rig / "viewer/dist", stage, ignore=shutil.ignore_patterns("social-preview.jpg"))
        shutil.copyfile(rig / "LICENSE", stage / "rig-license.txt")
    else:
        shutil.copytree(dest, stage, ignore=shutil.ignore_patterns("animations"))
    # Share the exact equipment builder with the offline catalog explorer.
    shutil.copyfile(db / "web/gym-equipment.js", stage / "gym-equipment.js")
    index = stage / "index.html"
    html = index.read_text()
    tag = '<script src="./gym-equipment.js"></script>'
    if tag not in html:
        if "</head>" not in html:
            sys.exit("Missing viewer head")
        index.write_text(html.replace("</head>", tag + "\n  </head>", 1))
    build_animations(output_dir=stage / "animations")
    package(root / "checks", stage)
    files = hashes(stage)
    files.pop("checksums.json", None)
    if args.verify:
        expected = json.loads((dest / "checksums.json").read_text())
        actual = hashes(dest)
        actual.pop("checksums.json", None)
        if expected != files or actual != expected:
            sys.exit("Stale viewer or animation files. Run --all or --animations.")
        print("Verified", len(files), "files")
    elif args.preview:
        run(sys.executable, "-m", "http.server", "8866", "--bind", "127.0.0.1", cwd=stage)
    else:
        (stage / "checksums.json").write_text(json.dumps(files,sort_keys=True,indent=2)+"\n")
        if dest.exists():
            dest.rename(root / "previous")
        try:
            stage.rename(dest)
        except BaseException:
            if (root/"previous").exists():
                (root / "previous").rename(dest)
            raise
