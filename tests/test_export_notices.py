import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from tools.build_manifest import NOTICES, PUBLIC_DATA, verify_resources


class ExportNotices(unittest.TestCase):
    def test_keep_notices_in_each_preset(self):
        presets = Path("game/export_presets.cfg").read_text().splitlines()
        filters = [line.split('"')[1].split(",") for line in presets if line.startswith("include_filter=")]
        self.assertEqual(len(filters), 3)
        for paths in filters:
            self.assertTrue(set(NOTICES + PUBLIC_DATA).issubset(paths))

    def test_check_files_not_just_filenames(self):
        with tempfile.TemporaryDirectory() as tmp:
            apk = Path(tmp, "test.apk")
            pc = Path(tmp, "test.exe")
            resources = {name: (Path("game") / name).read_bytes() for name in NOTICES + PUBLIC_DATA}
            paths = b"\0".join(name.encode() for name in resources)
            pack = paths + b"\0".join(resources.values())
            pc.write_bytes(pack)
            with ZipFile(apk, "w") as archive:
                for name, content in resources.items():
                    archive.writestr("assets/" + name, content)
            verify_resources(apk, [pc], NOTICES + PUBLIC_DATA)
            for key in PUBLIC_DATA:
                pc.write_bytes(pack.replace(resources[key], b""))
                with self.assertRaisesRegex(ValueError, key):
                    verify_resources(apk, [pc], NOTICES + PUBLIC_DATA)
            pc.write_bytes(paths)
            with self.assertRaisesRegex(ValueError, "test.exe"):
                verify_resources(apk, [pc], NOTICES + PUBLIC_DATA)
            pc.write_bytes(pack)
            with ZipFile(apk, "w") as archive:
                for name, content in resources.items():
                    archive.writestr("assets/" + name, content[:-1])
            with self.assertRaisesRegex(ValueError, "test.apk"):
                verify_resources(apk, [pc], NOTICES + PUBLIC_DATA)
