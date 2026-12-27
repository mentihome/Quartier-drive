"""Generate fictional QA assets in a new, disposable Godot atelier."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess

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


if __name__ == "__main__":
    from prepare import prepare

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("atelier", type=Path)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    args.atelier.mkdir(parents=True)
    prepare(args.checkout, args.atelier)
    for slot in create(args.atelier, args.full).values():
        subprocess.run(["blender", "--factory-startup", "-b", "-t", "2",
                        "--python-exit-code", "1", "-P", str(HERE / "build.py"),
                        "--", str(args.atelier.resolve()), slot], check=True)
