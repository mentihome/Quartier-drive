"""Generate three fictional visiting footballers without any atelier bindings."""
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def build(folder):
    for i, (base, style, height, skin) in enumerate([
        ("feminine", "bun", 1.74, "945637"),
        ("masculine", "short", 1.82, "c88060"),
        ("masculine", "bald", 1.78, "653a29"),
    ]):
        slot = str(53 + i)
        profile = dict(name=f"Visitor {i}", auto=False, years=27 + i, height=height,
                       base=base, style=style, skin=skin, outfit="tee", topcol="ef5428",
                       jean="242e46", hem=.17, bulk=.32 + .15*i)
        (folder/"profiles"/f"{slot}.json").write_text(json.dumps(profile))
        subprocess.run(["blender", "--factory-startup", "-b", "-t", "2",
                        "--python-exit-code", "1", "-P", str(HERE / "build.py"),
                        "--", str(folder.resolve()), slot], check=True)


if __name__ == "__main__":
    from prepare import prepare
    path = Path(sys.argv[2])
    (path/"profiles").mkdir(parents=True)
    prepare(Path(sys.argv[1]),path)
    build(path)
