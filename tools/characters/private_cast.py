"""Temporarily supply private roles to the existing Godot JSON export filter."""
import argparse
import base64
from contextlib import contextmanager
import json
from pathlib import Path
import re
import subprocess

ROLES = tuple(f"{kind}{index}" for kind in ("adult", "child") for index in range(6))
FIELDS = ("playable", "mobility", "walk_cycle", "run_cycle", "activity", "skills")


def assignments(atelier):
    roles = json.loads((atelier / "bindings.json").read_text(encoding="utf8"))
    if set(roles) != set(ROLES) or len(set(roles.values())) != len(ROLES):
        raise ValueError("Expected twelve distinct bindings")
    for role, slot in roles.items():
        if not re.fullmatch(r"[0-9]{2,6}", slot):
            raise ValueError("Invalid slot")
        profile = json.loads((atelier / "runtime" / f"{slot}.json").read_text(encoding="utf8"))
        if "years" in profile:
            age = profile["years"]
            if type(age) not in (int, float) or not 0 <= age <= 120 or (age >= 18) != role.startswith("adult"):
                raise ValueError(f"Invalid age for {role}")
        mode = {"child0": "wheel", "child2": "crawl"}.get(role, "walk")
        if profile.get("playable") is not role.startswith("adult") or profile.get("mobility") != mode:
            raise ValueError(f"Wrong age or mobility for {role}")
        yield role, slot, {k: profile[k] for k in FIELDS if k in profile}


@contextmanager
def stage(atelier, project):
    created = []
    try:
        for role, slot, profile in assignments(atelier):
            for suffix in ("", "_lod"):
                path = project / "world" / f"private_actor_{role}{suffix}.json"
                subprocess.run(["git", "check-ignore", "-q", str(path)], cwd=project, check=True)
                data = (atelier / "runtime" / f"{slot}{suffix}.glb").read_bytes()
                if data[:4] != b"glTF":
                    raise ValueError(f"Invalid GLB for {role}")
                with path.open("x", encoding="utf8") as f:
                    created.append(path)
                    path.chmod(0o600)
                    json.dump({"profile": profile, "glb": base64.b64encode(data).decode("ascii")}, f)
        yield
    finally:
        for path in created:
            path.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atelier", type=Path)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    if not args.command:
        parser.error("Supply a local Godot command")
    with stage(args.atelier, Path(__file__).resolve().parents[2] / "game"):
        subprocess.run(args.command, check=True)
