"""Run the leaf input test with the embedded Linux pack, using a Godot 4.8 editor.

Tests are deliberately excluded from the export. Concatenate only the input
helpers used by the regular route. All gameplay scripts come from the pack.
"""
from argparse import ArgumentParser
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess
import json
import os
import re


def fragment(name, start, end=None):
    text = Path("game/tests", name + ".gd").read_text()
    a = text.index(start)
    b = text.index(end, a) if end else len(text)
    return text[a:b].strip() + "\n"


def driver():
    source = "\n".join([
        'extends SceneTree\nconst Saves=preload("res://scripts/save_service.gd")\nvar w\nvar g',
        fragment("obstacles", "func keyboard(", "func steer("),
        fragment("obstacles", "func pos(", "func trial("),
        fragment("market_walk", "var practice", "func act("),
        fragment("ice_walk", "func _initialize(", "func grip("),
        fragment("ice_walk", "func tap(", "func thrust("),
        fragment("wash_walk", "func show(", "func pick_cell("),
        fragment("wash_walk", "func finish_wash("),
        fragment("leaf_walk", "const Leaves=")
    ])
    # The input helpers normally use 30 physics ticks/s and a 14 s walk budget.
    # Scale their timeouts only, keeping the game and the actual inputs untouched.
    source = source.replace("Engine.physics_ticks_per_second=30",
                            'Engine.physics_ticks_per_second=int(OS.get_environment("LEAF_HZ"))')
    source = source.replace("roundi(seconds*30)", "roundi(seconds*Engine.physics_ticks_per_second)")
    source = source.replace("for i in 420:", "for i in 14*Engine.physics_ticks_per_second:")
    return source.replace('func run():', '''func run():
	var stamp:=FileAccess.get_file_as_string("res://world/BUILD.txt").strip_edges()
	print("PACKAGE ",stamp," CLOCK ",Engine.physics_ticks_per_second)
	if stamp!="NEIGHBORS@"+OS.get_environment("LEAF_BUILD"):
		quit(2)
		return''')


def check(binary, revision, initial, resume, recovery=False):
    if not re.fullmatch("[0-9a-f]{40}", revision):
        raise ValueError("Supply the 40 digit build revision")
    if not binary.is_file():
        raise FileNotFoundError(binary)
    with TemporaryDirectory() as root:
        source = Path(root, "leaf-proof.gd")
        source.write_text(driver())
        profile = Path(root, "godot/app_userdata/NEIGHBORS")
        profile.mkdir(parents=True)
        (profile / "ice-test").touch()
        first = profile / "summer_v2.json"
        fourth = profile / "summer_v2_3.json"
        observed = []
        for stage in ["start", "retry", "finish", "check"]:
            hz = initial if stage in {"start", "check"} else resume
            env = dict(os.environ, XDG_DATA_HOME=root, LEAF_BUILD=revision, LEAF_STAGE=stage,
                       LEAF_HZ=str(hz), WASH_FRAMES="")
            result = subprocess.run([os.environ.get("GODOT", "godot"), "--headless", "--main-pack",
                str(binary.resolve()), "--fixed-fps", str(hz), "-s", str(source), "--quit-after", "4700"],
                cwd=root, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                text=True, timeout=160)
            log = result.stdout
            if (result.returncode or "LEAF PASS " + stage not in log
                    or f"PACKAGE NEIGHBORS@{revision} CLOCK {hz}" not in log
                    or re.search("ERROR:|leaked at exit|Assertion failed", log)):
                print(log[-1800:])
                raise SystemExit(1)
            observed.extend(re.findall(r"^(?:PARTIAL|RESTORED) (.+)$", log, re.M))
            if recovery and stage == "start":
                # Simulate a damaged fourth slot. Its last good checkpoint is
                # the actual result of the first pass, including moving leaves.
                untouched = first.read_bytes()
                fourth.with_suffix(".json.bak").write_bytes(untouched)
                bad = json.loads(untouched)
                bad["summer"]["leaves"]["02a"]["groups"][0] = [99999, -3]
                damaged = json.dumps(bad).encode()
                fourth.write_bytes(damaged)
                (profile / "summer_active").write_bytes(b"3")
            if recovery and stage == "check":
                archives = list(profile.glob("summer_v2_3.json.corrupt-*"))
                if first.read_bytes() != untouched or (profile / "summer_active").read_bytes() != b"3":
                    raise ValueError("Wrong slot changed")
                if len(archives) != 1 or archives[0].read_bytes() != damaged:
                    raise ValueError("Damaged file was not preserved")
                if json.loads(fourth.read_bytes())["summer"]["leaves"]["02a"]["done"] != 1:
                    raise ValueError("Incomplete job after recovery")
                print("SLOT RECOVERY PASS")
            print("PACK PASS", stage, revision, hz, flush=True)
        if len(observed) != 2 or observed[0] != observed[1]:
            raise ValueError("Changed positions after cold load")
        print("LEAF PACK PASS")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("binary", type=Path)
    parser.add_argument("revision")
    parser.add_argument("--rates", type=int, choices=(30, 60), nargs=2, default=(30, 30),
                        help="Physics ticks/s at acceptance and after restart")
    parser.add_argument("--recover", action="store_true",
                        help="Resume from a backup in a different, damaged test slot")
    args = parser.parse_args()
    check(args.binary, args.revision, *args.rates, recovery=args.recover)
