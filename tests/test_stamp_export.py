import subprocess
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from zipfile import ZipFile

from tools import stamp_export
from tools.build_manifest import verify_stamp


class StampExport(unittest.TestCase):
    def test_head_or_verified_second_parent(self):
        head, checkout = "a" * 40, "b" * 40
        self.assertEqual(stamp_export.revision(head, ""), ("NEIGHBORS@" + head + "\n").encode())
        commit = f"tree {'c' * 40}\nparent {'d' * 40}\nparent {head}\n\nmessage"
        with patch("tools.stamp_export.subprocess.check_output", return_value=commit):
            self.assertEqual(stamp_export.revision(checkout, head), stamp_export.revision(head, None))
            for invalid in ("d" * 40, head[:8], "z" * 40, "a" * 39 + "\n"):
                with self.assertRaises(ValueError):
                    stamp_export.revision(checkout, invalid)

    def test_stamp_is_scoped_to_one_export(self):
        with TemporaryDirectory() as folder:
            path = Path(folder, "BUILD.txt")
            status = (b"", "a" * 40, b"", "a" * 40)
            with patch.object(stamp_export, "RESOURCE", str(path)), \
                    patch.dict("os.environ", PR_HEAD=""), \
                    patch("tools.stamp_export.subprocess.check_output", side_effect=status), \
                    patch("tools.stamp_export.subprocess.run", side_effect=subprocess.CalledProcessError(1, "godot")):
                with self.assertRaises(subprocess.CalledProcessError):
                    stamp_export.export("Linux", "temp.x86_64")
                self.assertFalse(path.exists())
                path.write_bytes(b"untouched")
                with self.assertRaises(FileExistsError):
                    stamp_export.export("Windows", "temp.exe")
                self.assertEqual(path.read_bytes(), b"untouched")

    def test_stale_packages(self):
        presets = Path("game/export_presets.cfg").read_text().splitlines()
        self.assertEqual(sum(stamp_export.RESOURCE in row for row in presets if row.startswith("include_filter=")), 3)
        with TemporaryDirectory() as folder:
            apk, exe = Path(folder, "probe.apk"), Path(folder, "probe.exe")
            label = stamp_export.revision("f" * 40, None)
            with ZipFile(apk, "w") as archive:
                archive.writestr("assets/" + stamp_export.RESOURCE, label)
            exe.write_bytes(stamp_export.RESOURCE.encode() + b"\0" + label)
            verify_stamp(apk, [exe], label)
            with self.assertRaisesRegex(ValueError, "Android"):
                verify_stamp(apk, [exe], b"old")
            exe.write_bytes(b"old")
            with self.assertRaisesRegex(ValueError, "probe.exe"):
                verify_stamp(apk, [exe], label)
