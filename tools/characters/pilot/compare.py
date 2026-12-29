"""Record two copies of the same Godot route using isolated synthetic profiles."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[2] / "game"
ATELIER = Path("godot/app_userdata/NEIGHBORS/atelier")


def capture(home, dest, script, frames, marker):
    (dest / "frames").mkdir(parents=True)
    env = dict(os.environ, XDG_DATA_HOME=str(home))
    cmd = [env.get("GODOT", "godot"), "--path", str(PROJECT),
           "--resolution", "960x540", "--audio-driver", "Dummy",
           "--disable-vsync", "--fixed-fps", "20", "--quit-after", "580",
           "-s", str(script), "--", str(dest), "unused", "after"]
    result = subprocess.run(cmd, env=env, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, timeout=1800)
    (dest / "engine.log").write_text(result.stdout)
    if result.returncode or marker not in result.stdout or "ERROR:" in result.stdout:
        raise RuntimeError(f"Check {dest / 'engine.log'}")
    if len(list((dest / "frames").glob("*.png"))) != frames:
        raise RuntimeError(f"Incomplete capture: {dest}")


def compare(base, pilot, out):
    if out.is_relative_to(PROJECT.parent):
        raise ValueError("Keep raw footage outside the checkout")
    out.mkdir(parents=True, exist_ok=False)
    for slot, name in (("41", "Test A"), ("42", "Test B"), ("43", "Test C")):
        profile = json.loads((base / "runtime" / (slot + ".json")).read_text())
        if profile["name"] != name:
            raise ValueError("Expected fixture_cast output only")
    for mode in ("before", "after"):
        for route, script, frames, marker in [
            ("route", HERE.parent / "character_review.gd", 400, "REVIEW PASS"),
            ("camera", HERE / "camera.gd", 184, "PILOT CAMERA PASS"),
            ("catch", HERE / "catch.gd", 46, "CATCH PASS"),
            ("grill", HERE / "grill.gd", 74, "GRILL PASS"),
        ]:
            with tempfile.TemporaryDirectory() as tmp:
                home = Path(tmp)
                atelier = home / ATELIER
                runtime = atelier / "runtime"
                runtime.mkdir(parents=True)
                for slot in ("41", "42", "43"):
                    source = pilot / ATELIER if mode == "after" and slot == "41" else base
                    for ext in (".json", ".glb", "_mid.glb", "_lod.glb"):
                        shutil.copyfile(source / "runtime" / (slot + ext), runtime / (slot + ext))
                roles = {"adult0": "41", "adult4": "42", "child0": "43"}
                if route == "catch":
                    roles = {"adult4": "41", "child0": "43"}
                (atelier / "bindings.json").write_text(json.dumps(roles))
                capture(home, out / mode / route, script, frames, marker)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("base", "pilot", "out"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(args.base.resolve(), args.pilot.resolve(), args.out.resolve())
