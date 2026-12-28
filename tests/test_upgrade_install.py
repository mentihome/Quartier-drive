"""Exercise the emulator install guard without a device or an APK."""

import shutil
import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory


@unittest.skipUnless(shutil.which("bash"), "Bash is needed for the hosted Linux job")
class UpgradeInstallTests(unittest.TestCase):
    def test_continue_target(self):
        for value, expected in [
            ("I godot : NEIGHBORS menu target 313 450\r\n", "313 450"),
            ("NEIGHBORS menu target 190 360\nNEIGHBORS menu target 240 334", "240 334"),
            ("NEIGHBORS menu target 0 0", ""),
            ("NEIGHBORS menu target 1280 496", ""),
            ("NEIGHBORS menu target 310 720", ""),
            ("NEIGHBORS menu target -2 480", ""),
            ("NEIGHBORS menu target 290 422 trailing", ""),
            ("NEIGHBORS menu frame gl_compatibility lights 8", ""),
        ]:
            with self.subTest(value=value):
                result = subprocess.run(
                    ["bash", "-c", "set -euo pipefail; source tools/ci_install.sh; menu_target"],
                    input=value, capture_output=True, text=True, cwd=Path(__file__).resolve().parents[1],
                )
                self.assertEqual(result.returncode == 0, bool(expected))
                self.assertEqual(result.stdout.strip(), expected)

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

    def test_boot_diagnostics_do_not_mistake_saved_progress_for_a_working_renderer(self):
        helper = Path(__file__).resolve().parents[1] / "tools" / "ci_install.sh"
        startup = "I godot : NEIGHBORS menu frame gl_compatibility lights 8\n"
        with TemporaryDirectory() as tmp:
            log = Path(tmp) / "launch.log"
            for entry, result in [
                ("", 1),
                ("--------- beginning of main", 1),
                ("I godot : Godot Engine v4.8", 1),
                ("I godot : NEIGHBORS menu frame gl_compatibility lights 4", 1),
                (startup, 0),
                (startup + "E godot : ERROR: SceneShaderGLES3: Program linking failed:", 1),
                (startup + "E godot : Fragment shader active uniforms exceed GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)", 1),
                (startup + "E godot : SCRIPT ERROR: Invalid access", 1),
                (startup + "E AndroidRuntime: FATAL EXCEPTION: main", 1),
            ]:
                with self.subTest(entry=entry):
                    log.write_text(entry, encoding="utf-8")
                    p = subprocess.run(
                        ["bash", "-eu", "-c", 'source "$1"; check_android_rendering "$2"', "check", helper, log],
                        cwd=tmp, text=True, capture_output=True, timeout=5, check=False,
                    )
                    self.assertEqual(p.returncode, result, (p.stdout, p.stderr))
