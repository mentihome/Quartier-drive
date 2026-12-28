"""Public build provenance. Never include a key, certificate file or machine path."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys


def output(*args):
    return subprocess.check_output(args, text=True).strip()


def manifest(apk, desktop):
    sdk = Path(os.environ["ANDROID_HOME"]) / "build-tools/36.1.0"
    package = output(sdk / "aapt", "dump", "badging", apk).splitlines()[0]
    identity = dict(re.findall(r"\b(name|versionCode|versionName)='([^']+)'", package))
    cert_info = output(sdk / "apksigner", "verify", "--print-certs", apk)
    digests = re.findall(r"^Signer #\d+ certificate SHA-256 digest: ([0-9a-f]{64})$", cert_info, re.M)
    if len(digests) != 1 or len(identity) != 3:
        raise ValueError("Missing or ambiguous signing identity")
    checkout = output("git", "rev-parse", "HEAD")
    if os.environ.get("GITHUB_SHA", checkout) != checkout:
        raise ValueError("CI did not build its scheduled revision")
    if output("git", "status", "--porcelain", "--untracked-files=normal", "--", "game"):
        raise ValueError("Game changed since checkout")
    files = {}
    for binary in [apk, *desktop]:
        with binary.open("rb") as stream:
            files[binary.name] = hashlib.file_digest(stream, "sha256").hexdigest()
    return {
        "checkout": checkout,
        "tree": output("git", "rev-parse", "HEAD^{tree}"),
        "game_tree": output("git", "rev-parse", "HEAD:game"),
        "head": os.environ.get("PR_HEAD") or checkout,
        "base": os.environ.get("PR_BASE") or None,
        "godot": output(os.environ.get("GODOT", "godot"), "--version"),
        "android": {**identity, "certificate_sha256": digests[0], "type": "debug"},
        "sha256": files,
    }


if __name__ == "__main__":
    print(json.dumps(manifest(Path(sys.argv[1]), [Path(p) for p in sys.argv[2:]]), indent=2))
