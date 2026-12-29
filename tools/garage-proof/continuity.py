"""Check M05 with two exported APK asset sets. No Android installation."""
import argparse
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile

def stage(apk, sha, target):
    with ZipFile(apk) as src, ZipFile(target, "x") as bundle:
        assert src.read("assets/world/BUILD.txt").decode().strip() == "NEIGHBORS@" + sha
        for entry in src.infolist():
            if entry.filename.startswith("assets/") and not entry.is_dir():
                bundle.writestr(entry.filename[7:], src.read(entry))

def run(pack, sha, home, mode):
    engine = os.environ.get("GODOT", "godot")
    script = Path(__file__).with_suffix(".gd").resolve()
    env = dict(os.environ, XDG_DATA_HOME=str(home), EXPECT_COMMIT=sha, CUP_MODE=mode)
    check = subprocess.run([engine, "--headless", "--fixed-fps", "30", "--main-pack",
                            str(pack), "-s", str(script), "--quit-after", "820"],
                           cwd=home, env=env, capture_output=True, text=True, timeout=160)
    log = check.stdout + check.stderr
    if check.returncode or "ERROR:" in log or f"CONTINUITY PASS {mode} " not in log:
        raise RuntimeError(log)
    print(log.strip().splitlines()[-1], flush=True)

def main():
    if not __debug__:
        raise RuntimeError("This test requires Python assertions")
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ["before", "before_sha", "after", "after_sha"]:
        parser.add_argument(name)
    args = parser.parse_args()
    with TemporaryDirectory() as work:
        root = Path(work)
        old, new = root / "old.zip", root / "new.zip"
        stage(args.before, args.before_sha, old)
        stage(args.after, args.after_sha, new)
        for ride in (False, True):
            home = root / ("ride" if ride else "legacy")
            home.mkdir()
            (home / "cup-only").touch()
            run(new if ride else old, args.after_sha if ride else args.before_sha,
                home, "ride" if ride else "old")
            save = home / "godot/app_userdata/NEIGHBORS/summer_v2.json"
            first = json.loads(save.read_text())
            if ride:
                # Damage only a generated test file after validating the backup.
                backup = json.loads(save.with_suffix(".json.bak").read_text())
                assert backup["summer"]["choices"]["M05-time-3"] > 0
                save.write_bytes(b"test interruption")
            run(new, args.after_sha, home, "restore" if ride else "walk")
            if ride:
                assert any(p.read_bytes() == b"test interruption"
                           for p in save.parent.glob(save.name + ".corrupt-*"))
            result = json.loads(save.read_text())
            assert result["summer"]["club"] == first["summer"]["club"] + 5
            assert result["reputation"] == first["reputation"] + 10
            run(new, args.after_sha, home, "reopen")
            final = json.loads(save.read_text())
            for field in ("wallet", "club", "rewarded", "best", "choices", "ledger"):
                assert final["summer"][field] == result["summer"][field], field
            print("SAVE PASS", home.name, flush=True)

if __name__ == "__main__":
    main()
