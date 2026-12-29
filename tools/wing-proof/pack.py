"""Run the derby or the vehicle fixture directly in an embedded Godot pack. This does not run the target OS."""
import argparse
import os
from pathlib import Path
import re
import subprocess
from zipfile import ZipFile
from tempfile import TemporaryDirectory
from textwrap import indent


def driver(test):
    # Exports omit the tests. Feed only the fixture and input helpers from
    # this checkout to the editor, which loads the game from the pack.
    tests = Path("game/tests")
    world = (tests / "world_corridor.gd").read_text()
    actions = (tests / "match_input.gd").read_text()
    folder = Path(__file__).parent if test == "visibility" else tests
    route = (folder / f"{test}.gd").read_text()
    source = world[:world.index("func walk(")]
    source += actions[actions.index("func keyboard("):actions.index("func run(")]
    if test == "shot_feet":
        # Exported games omit res://tests. Keep the bone and mesh data in
        # the actual package and inject the read-only sampler from this checkout.
        sampler = (tests / "trainer_probe.gd").read_text()
        fields = sampler[sampler.index("var stance:"):]
        route = route.replace('class ShoeProbe extends "res://tests/trainer_probe.gd":',
                              'class Trainer extends SkeletonModifier3D:\n' +
                              indent(fields, "\t") + '\nclass ShoeProbe extends Trainer:')
    source += route.split("\n", 1)[1]
    return source.replace("func run():", """func run():
	var stamp:=FileAccess.get_file_as_string("res://world/BUILD.txt").strip_edges()
	print("PACKAGE ",stamp)
	if stamp!="NEIGHBORS@"+OS.get_environment("EXPECT_COMMIT"):
		quit(2)
		return""")


def check_apk(binary, revision, renderer=None, estate=False):
    # Android puts the contents of res:// below assets/. Mount just those
    # bytes for the host editor. The APK and the player's app are untouched.
    with TemporaryDirectory() as temp:
        bundle = Path(temp, "assets.zip")
        with ZipFile(binary) as apk, ZipFile(bundle, "x") as assets:
            for entry in apk.infolist():
                if entry.is_dir() or not entry.filename.startswith("assets/"):
                    continue
                name = entry.filename[len("assets/"):]
                assets.writestr(name, apk.read(entry))
        verify(bundle, revision, renderer, estate)


def verify(binary, revision, renderer=None, estate=False):
    if not re.fullmatch("[0-9a-f]{40}", revision):
        raise ValueError("Supply the full game revision")
    cases = [("close_control", "CLOSE CONTROL PASS"), ("wing_derby", "WING DERBY PASS"),
             ("pass_preview", "PASS PREVIEW PASS"), ("shot_step", "SHOT STEP PASS"),
             ("shot_feet", "SHOT FEET PASS"),
             ("crowd_detail", "CROWD DETAIL PASS"),
             ("quarter_sound", "QUARTER SOUND PASS"),
             ("garage_cup", "GARAGE CUP PASS"),
             ("garden_view", "GARDEN CAMERA PASS")]
    flags = ["--headless", "--fixed-fps", "30", "--quit-after", "960"]
    if estate:
        cases = [("estate", "ESTATE PASS")]
    elif renderer:
        cases = [("visibility", "VISIBILITY PASS " + renderer)]
        flags = ["--rendering-method", renderer, "--resolution", "1280x720", "--audio-driver", "Dummy",
                 "--fixed-fps", "15", "--quit-after", "100"]
    for test, marker in cases:
        options = flags
        if test == "shot_feet":
            options = ["--headless", "--fixed-fps", "60", "--quit-after", "2600"]
        with TemporaryDirectory() as profile:
            source = Path(profile, "route.gd")
            source.write_text(driver(test))
            command = [os.environ.get("GODOT", "godot"), "--main-pack", str(binary.resolve(strict=True)),
                       *options, "-s", str(source)]
            env = dict(os.environ, XDG_DATA_HOME=profile, EXPECT_COMMIT=revision, METHOD=renderer or "")
            result = subprocess.run(command, cwd=profile, env=env, capture_output=True, text=True,
                                    timeout=1250 if renderer else 180)
            log = result.stdout + result.stderr
            if (result.returncode or marker not in log or "PACKAGE NEIGHBORS@" + revision not in log
                    or re.search(r"ERROR:|leaked at exit|Assertion failed", log)):
                print(log[-1600:])
                raise SystemExit(1)
            if renderer or test in {"shot_feet", "garden_view"}:
                for line in log.splitlines():
                    if line.startswith(("MEASURE ", "RECEPTION PASS", "SHOT FEET PASS", "GARDEN CAMERA PASS ·")):
                        print(line)
            print(binary.name, test, revision, marker, flush=True)


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("binary", type=Path)
    args.add_argument("revision")
    selection = args.add_mutually_exclusive_group()
    selection.add_argument("--estate", action="store_true",
                           help="Check the vehicle meshes, pivots and indexed wash hits in this pack")
    selection.add_argument("--renderer", choices=["gl_compatibility", "mobile", "forward_plus"],
                           help="Run the pixel comparison in a graphical session instead of headless input tests")
    options = args.parse_args()
    if options.binary.suffix.lower() == ".apk":
        check_apk(options.binary, options.revision, options.renderer, options.estate)
    else:
        verify(options.binary, options.revision, options.renderer, options.estate)
