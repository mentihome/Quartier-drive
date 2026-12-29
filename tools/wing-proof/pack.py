"""Drive M06 directly in an embedded Godot pack. This does not run the target OS."""
import argparse
import os
from pathlib import Path
import re
import subprocess
from zipfile import ZipFile
from tempfile import TemporaryDirectory


def driver(test):
    # Exports omit the tests. Feed only the fixture and input helpers from
    # this checkout to the editor, which loads the game from the pack.
    tests = Path("game/tests")
    world = (tests / "world_corridor.gd").read_text()
    actions = (tests / "match_input.gd").read_text()
    route = (tests / f"{test}.gd").read_text()
    source = world[:world.index("func walk(")]
    source += actions[actions.index("func keyboard("):actions.index("func run(")]
    source += route.split("\n", 1)[1]
    return source.replace("func run():", """func run():
	var stamp:=FileAccess.get_file_as_string("res://world/BUILD.txt").strip_edges()
	print("PACKAGE ",stamp)
	if stamp!="NEIGHBORS@"+OS.get_environment("EXPECT_COMMIT"):
		quit(2)
		return""")


def check_apk(binary, revision):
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
        verify(bundle, revision)


def verify(binary, revision):
    if not re.fullmatch("[0-9a-f]{40}", revision):
        raise ValueError("Supply the full game revision")
    for test, marker in [("close_control", "CLOSE CONTROL PASS"), ("wing_derby", "WING DERBY PASS")]:
        with TemporaryDirectory() as profile:
            source = Path(profile, "route.gd")
            source.write_text(driver(test))
            command = [os.environ.get("GODOT", "godot"), "--headless", "--main-pack",
                       str(binary.resolve(strict=True)), "--fixed-fps", "30", "-s", str(source),
                       "--quit-after", "960"]
            result = subprocess.run(command, cwd=profile, env=dict(os.environ, XDG_DATA_HOME=profile,
                                    EXPECT_COMMIT=revision), capture_output=True, text=True, timeout=180)
            log = result.stdout + result.stderr
            if (result.returncode or marker not in log or "PACKAGE NEIGHBORS@" + revision not in log
                    or re.search(r"ERROR:|leaked at exit|Assertion failed", log)):
                print(log[-1600:])
                raise SystemExit(1)
            print(binary.name, test, revision, marker, flush=True)


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("binary", type=Path)
    args.add_argument("revision")
    options = args.parse_args()
    if options.binary.suffix.lower() == ".apk":
        check_apk(options.binary, options.revision)
    else:
        verify(options.binary, options.revision)
