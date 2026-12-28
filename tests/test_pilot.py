import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tools.characters.pilot import build_pilot as pilot


class PilotTests(unittest.TestCase):
    def test_hash_rejection_for_changed_asset(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            (directory / "Male_Adult_20.fbx").write_bytes(b"not the approved model")
            with self.assertRaisesRegex(ValueError, "Unexpected asset"):
                pilot.inputs(directory, False)

    def test_missing_assets_are_offline_by_default(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(pilot, "urlopen") as fetch:
            with self.assertRaises(FileNotFoundError):
                pilot.inputs(Path(tmp), False)
            fetch.assert_not_called()

    def test_never_replace_existing_home(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            for name in ("source", "runtime"):
                (base / name).mkdir()
            (base / "source/41.blend").touch()
            (base / "runtime/41.json").write_text('{"name":"Test A","playable":true}')
            with self.assertRaisesRegex(ValueError, "new directory"):
                pilot.build(base, base, base)
