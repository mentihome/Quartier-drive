"""Stamp only the current export, leaving the shared project clean."""
import os
import re
import subprocess
import sys
from pathlib import Path


RESOURCE = "world/BUILD.txt"


def revision(checkout, requested):
    """The Actions PR build checks out a temporary merge, not the feature head."""
    if re.fullmatch("[0-9a-f]{40}", checkout) is None:
        raise ValueError("No valid checkout")
    if requested and requested != checkout:
        if re.fullmatch("[0-9a-f]{40}", requested) is None:
            raise ValueError("Invalid PR head")
        # A shallow CI clone still carries both parents in its commit object.
        commit = subprocess.check_output(["git", "cat-file", "commit", checkout], text=True)
        parents = [x[7:] for x in commit.split("\n\n", 1)[0].splitlines() if x.startswith("parent ")]
        if len(parents) != 2 or requested != parents[1]:
            raise ValueError("PR head does not match the checked-out merge")
    return ("NEIGHBORS@" + (requested or checkout) + "\n").encode("ascii")


def export(preset, target):
    option = {"Android": "--export-debug", "Windows": "--export-release", "Linux": "--export-release"}[preset]
    if subprocess.check_output(["git", "status", "--porcelain", "--", "game"]):
        raise ValueError("Export needs an unchanged game tree")
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
    data = revision(head, os.environ.get("PR_HEAD"))
    stamp = Path("game", RESOURCE)
    stream = stamp.open("xb")
    try:
        with stream:
            stream.write(data)
        subprocess.run([os.environ.get("GODOT", "godot"), "--headless", "--path", "game",
                        option, preset, target], check=True)
    finally:
        if stamp.exists() and data.startswith(stamp.read_bytes()):
            stamp.unlink()


if __name__ == "__main__":
    export(*sys.argv[1:])
