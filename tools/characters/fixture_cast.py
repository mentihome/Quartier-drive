"""Generate fictional QA assets in a new, disposable Godot atelier."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
FIXTURES = HERE / "fixtures"
# Additional synthetic size and mobility cases, not character designs.
CASES = [
    ("adult2", 45, 1.72, "bald", "993d61"),
    ("adult3", 26, 1.81, "short", "687345"),
    ("adult4", 28, 1.69, "short", "284a82"),
    ("adult5", 54, 1.75, "long", "a45030"),
    ("child1", 8, 1.28, "short", "487681"),
    ("child2", 1, .77, "fine", "65914c"),
    ("child3", 6, 1.15, "bun", "785da4"),
    ("child4", 7, 1.21, "short", "9e6142"),
    ("child5", 3, .96, "short", "4a7096"),
]


def create(folder, full):
    bindings = json.loads((FIXTURES / "bindings.json").read_text())
    profiles = folder / "profiles"
    profiles.mkdir()
    for slot in bindings.values():
        shutil.copyfile(FIXTURES / f"{slot}.json", profiles / f"{slot}.json")
    if full:
        for i, (role, years, height, style, color) in enumerate(CASES, 44):
            profile = dict(name=f"Test {i}", auto=False, years=years, height=height,
                           base="masculine" if i % 2 == 0 else "feminine",
                           style=style, topcol=color, hem=.21, bulk=.25 + .09 * (i % 5))
            (profiles / f"{i}.json").write_text(json.dumps(profile))
            bindings[role] = str(i)
    (folder / "bindings.json").write_text(json.dumps(bindings))
    return bindings


def record_cast(root, manifest, full):
    files = sorted((root / "game/cast").glob("*.res"))
    if len(files) != 15:
        raise RuntimeError("Incomplete public roster")
    lines = []
    previous = set() if full else set(manifest.read_text().splitlines())
    for path in files:
        line = f"{hashlib.sha256(path.read_bytes()).hexdigest()}  game/cast/{path.name}"
        if not full and path.name != "adult0.res" and line not in previous:
            raise RuntimeError(f"Unrelated change to {path.name}, leaving manifest intact")
        lines.append(line)
    manifest.write_text("\n".join(lines) + "\n")


def paired_head(folder, assets):
    # Operate on a freshly generated public Test A only. Never read local bindings.
    pilot = HERE / "pilot"
    stage = folder / "paired"
    stage.mkdir()
    subprocess.run([sys.executable, str(pilot / "maps.py"), str(assets), str(stage)], check=True)
    subprocess.run(["blender", "--factory-startup", "-b", "--disable-autoexec",
                    str(folder / "source/41.blend"), "-t", "2", "--python-exit-code", "1",
                    "-P", str(pilot / "paired.py"), "--", str(assets), str(stage)], check=True)
    shutil.copyfile(pilot / "LICENSE-Rocketbox.md", stage / "LICENSE-Rocketbox.md")
    shutil.copyfile(stage / "41_mid.glb", folder / "runtime/41_mid.glb")


if __name__ == "__main__":
    from prepare import prepare

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("atelier", type=Path)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--bundle", action="store_true", help="Package a fresh synthetic cast for Godot")
    parser.add_argument("--paired-assets", type=Path,
                        help="Verified Rocketbox folder. Build only adult0 unless --full is set.")
    args = parser.parse_args()
    if args.bundle and not (args.full or args.paired_assets):
        parser.error("--bundle requires --full or --paired-assets")
    if args.paired_assets:
        from pilot.build_pilot import inputs
        args.paired_assets = args.paired_assets.resolve()
        inputs(args.paired_assets, download=False)
    args.atelier.mkdir(parents=True)
    prepare(args.checkout, args.atelier)
    roles = create(args.atelier, args.full)
    if args.paired_assets:
        if not args.full:
            roles = {"adult0": "41"}
            (args.atelier / "bindings.json").write_text(json.dumps(roles))
        fixture = args.atelier / "profiles/41.json"
        fixture.write_text(json.dumps(dict(json.loads(fixture.read_text()), tailored_sleeve=True)))
    for slot in roles.values():
        subprocess.run(["blender", "--factory-startup", "-b", "-t", "2",
                        "--python-exit-code", "1", "-P", str(HERE / "build.py"),
                        "--", str(args.atelier.resolve()), slot], check=True)
    if args.paired_assets:
        paired_head(args.atelier.resolve(), args.paired_assets)
    if args.bundle:
        import os
        from visitors import build
        if args.full:
            build(args.atelier)
        root = HERE.parents[1]
        subprocess.run([os.environ.get("GODOT","godot"), "--headless", "--path", str(root/"game"),
                        "-s", str(HERE/"bundle_public.gd")],
                       env=dict(os.environ, SYNTHETIC_RUNTIME=str((args.atelier/"runtime").resolve()),
                                SYNTHETIC_PILOT_ONLY="0" if args.full else "1"), check=True)
        record_cast(root, HERE / "cast.sha256", args.full)
