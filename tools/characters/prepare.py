"""Extract only the CC0 mesh, rig and morph files from a local MakeHuman checkout."""

import argparse
import itertools
from pathlib import Path
import shutil


def assets():
    if __package__:
        from .sculpt import targets
    else:
        from sculpt import targets
    for _, path in targets():
        yield path
    yield "3dobjs/base.obj"
    yield "rigs/default.mhskel"
    yield "rigs/default_weights.mhw"
    for gender, age in itertools.product(("male", "female"), ("child", "young")):
        yield f"targets/macrodetails/caucasian-{gender}-{age}.target"
        for muscle, mass in itertools.product(("average", "max"), repeat=2):
            yield f"targets/macrodetails/universal-{gender}-{age}-{muscle}muscle-{mass}weight.target"
    for shape in (
        "chin/chin-width-incr",
        "chin/chin-width-decr",
        "chin/chin-prominent-incr",
        "nose/nose-width2-incr",
        "head/head-round",
        "head/head-square",
        "head/head-fat-incr",
    ):
        yield "targets/" + shape + ".target"


def prepare(checkout, destination):
    source = checkout / "makehuman/data"
    files = [(source / name, destination / "data" / name) for name in assets()]
    files.append((checkout / "LICENSE.ASSETS.md", destination / "data/CC0.md"))
    for path, _ in files:
        if not path.is_file():
            raise FileNotFoundError(path)
    for path, output in files:
        output.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(path, output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    prepare(args.checkout, args.destination)
