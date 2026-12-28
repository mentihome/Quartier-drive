"""Exercise the emulator install guard without a device or an APK."""

import shutil
import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory


@unittest.skipUnless(shutil.which("bash"), "Bash is needed for the hosted Linux job")
class UpgradeInstallTests(unittest.TestCase):
    def simulate(self, scenario):
        script = r"""
set -euo pipefail
scenario=$1
source "$4"
sleep() { echo wait; }
device() {
    case "$*" in
        'shell pm path android')
            case "$scenario" in
                missing) echo 'service not found'; return 0 ;;
                delayed) if [[ ! -f ready ]]; then touch ready; return 1; fi ;;
            esac
            echo 'package:/system/framework/framework-res.apk' ;;
        install*)
            echo "$*"
            if [[ "$scenario" == broken ]]; then return 9; fi ;;
        *) exit 64 ;;
    esac
}
install_test_apk "$2"
install_test_apk -r "$3"
"""
        with TemporaryDirectory() as tmp:
            helper = Path(__file__).resolve().parents[1] / "tools" / "ci_install.sh"
            return subprocess.run(
                ["bash", "-c", script, "fixture", scenario, "before.apk", "after.apk", helper],
                cwd=tmp, text=True, capture_output=True, timeout=5, check=False,
            )

    def test_delayed_service_preserves_update_mode(self):
        p = self.simulate("delayed")
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertEqual(p.stdout.splitlines(), [
            "wait",
            "install --no-streaming --no-incremental before.apk",
            "install --no-streaming --no-incremental -r after.apk",
        ])

    def test_missing_service_never_installs(self):
        p = self.simulate("missing")
        self.assertEqual(p.returncode, 1)
        self.assertNotIn("install", p.stdout)
        self.assertIn("package manager", p.stderr)

    def test_failed_install_is_not_repeated(self):
        p = self.simulate("broken")
        self.assertEqual(p.returncode, 9)
        self.assertEqual(p.stdout.splitlines(), ["install --no-streaming --no-incremental before.apk"])
