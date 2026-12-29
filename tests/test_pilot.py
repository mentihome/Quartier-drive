import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tools.characters.fixture_cast import record_cast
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

    def test_pilot_cannot_bless_an_unrelated_resource(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / "game/cast"
            folder.mkdir(parents=True)
            for index in range(15):
                (folder / f"adult{index}.res").write_bytes(b"fixture")
            manifest = root / "cast.sha256"
            record_cast(root, manifest, True)
            (folder / "adult0.res").write_bytes(b"pilot")
            record_cast(root, manifest, False)
            updated = manifest.read_text()
            (folder / "adult1.res").write_bytes(b"unrelated")
            with self.assertRaisesRegex(RuntimeError, "adult1.res"):
                record_cast(root, manifest, False)
            self.assertEqual(manifest.read_text(), updated)

    def test_never_replace_existing_home(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            for name in ("source", "runtime"):
                (base / name).mkdir()
            (base / "source/41.blend").touch()
            (base / "runtime/41.json").write_text('{"name":"Test A","playable":true}')
            with self.assertRaisesRegex(ValueError, "new directory"):
                pilot.build(base, base, base)
