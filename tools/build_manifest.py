"""Public build provenance. Never include a key, certificate file or machine path."""
import hashlib
import json
import mmap
import os
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZipFile

if __package__:
    from .stamp_export import PUBLIC_CAST, RESOURCE, revision, verify_public_cast
else:
    from stamp_export import PUBLIC_CAST, RESOURCE, revision, verify_public_cast


NOTICES = ("world/DATA-LICENSE.md", "world/oak/EZ-Tree-LICENSE.txt", "world/oak/SOURCES.md")
PUBLIC_DATA = ("world/dialogue.json", "world/MISSION_REGISTRY.json")


def verify_resources(apk, desktop, resources):
    """Verify the actual files in the APK and the unencrypted embedded desktop packs."""
    expected = {path: (Path("game") / path).read_bytes() for path in resources}
    with ZipFile(apk) as archive:
        for path, content in expected.items():
            if not content or archive.read("assets/" + path) != content:
                raise ValueError(f"{apk.name} has an incomplete resource for {path}")
    for binary in desktop:
        with binary.open("rb") as stream, mmap.mmap(stream.fileno(), 0, access=mmap.ACCESS_READ) as data:
            for path, content in expected.items():
                if data.find(path.encode()) < 0 or data.find(content) < 0:
                    raise ValueError(f"{binary.name} lacks the complete resource for {path}")


def output(*args):
    return subprocess.check_output(args, text=True).strip()


def verify_stamp(apk, desktop, content):
    with ZipFile(apk) as archive:
        if archive.read("assets/" + RESOURCE) != content:
            raise ValueError("Wrong commit in Android menu")
    for binary in desktop:
        with binary.open("rb") as stream, mmap.mmap(stream.fileno(), 0, access=mmap.ACCESS_READ) as data:
            if data.find(RESOURCE.encode()) < 0 or data.find(content) < 0:
                raise ValueError(f"Wrong commit in {binary.name} menu")


def manifest(apk, desktop):
    verify_public_cast()
    verify_resources(apk, desktop, NOTICES + PUBLIC_DATA + PUBLIC_CAST)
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
    verify_stamp(apk, desktop, revision(checkout, os.environ.get("PR_HEAD")))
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
