"""Build the MIT Rocketbox pilot in a disposable, offline Godot data home."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
REV = "0943055db6ec570bcef9f2c8b41c9e5467c808f9"
ROOT = f"https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/{REV}/Assets/Avatars/Adults/Male_Adult_20/"


def verify(path, expected):
    if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Unexpected asset contents: {path.name}")


def inputs(folder, download):
    for line in (HERE / "SHA256SUMS").read_text().splitlines():
        checksum, name = line.split()
        path = folder / name
        if download and not path.exists():
            folder.mkdir(parents=True, exist_ok=True)
            directory = "Export/" if name.endswith(".fbx") else "Textures/"
            with urlopen(ROOT + directory + name, timeout=90) as response:
                data = response.read(20 * 1024 * 1024)
            if hashlib.sha256(data).hexdigest() != checksum:
                raise ValueError(f"Invalid download: {name}")
            with path.open("xb") as target:
                target.write(data)
        verify(path, checksum)


def build(base, assets, home):
    rig = base / "source/41.blend"
    profile = json.loads((base / "runtime/41.json").read_text())
    if not rig.is_file() or profile.get("name") != "Test A" or not profile["playable"]:
        raise ValueError("Use the existing synthetic fixture_cast.py output for slot 41")
    if home.exists() or home.is_relative_to(HERE.parents[2]):
        raise ValueError("Choose a new directory outside the checkout")
    home.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=home.parent) as tmp:
        tmp = Path(tmp)
        stage = tmp / "stage"
        stage.mkdir()
        subprocess.run([sys.executable, str(HERE / "maps.py"), str(assets), str(stage)], check=True)
        subprocess.run(["blender", "--factory-startup", "-b", "--disable-autoexec",
                        str(rig), "-t", "2", "--python-exit-code", "1",
                        "-P", str(HERE / "retarget.py"), "--", str(assets), str(stage)], check=True)
        prepared = tmp / "pilot"
        atelier = prepared / "godot/app_userdata/NEIGHBORS/atelier"
        runtime = atelier / "runtime"
        runtime.mkdir(parents=True)
        shutil.copyfile(HERE / "LICENSE-Rocketbox.md", prepared / "LICENSE-Rocketbox.md")
        (stage / "41.blend").rename(prepared / "41.blend")
        for suffix in ("", "_mid", "_lod"):
            name = "41" + suffix + ".glb"
            (stage / name).rename(runtime / name)
        keys = ("playable", "mobility", "height", "walk_cycle", "run_cycle")
        (runtime / "41.json").write_text(json.dumps({k: profile[k] for k in keys}))
        (atelier / "bindings.json").write_text('{"adult0":"41"}')
        prepared.rename(home)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base", type=Path)
    parser.add_argument("assets", type=Path)
    parser.add_argument("home", type=Path)
    parser.add_argument("--fetch", action="store_true", help="Download missing pinned MIT assets")
    options = parser.parse_args()
    inputs(options.assets.resolve(), options.fetch)
    build(options.base.resolve(), options.assets.resolve(), options.home.resolve())
