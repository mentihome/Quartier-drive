import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tools.stamp_export import PUBLIC_CAST, export, verify_public_cast


class PublicCastExport(unittest.TestCase):
    def test_public_content_and_presets(self):
        verify_public_cast()
        self.assertEqual(len(PUBLIC_CAST), 15)
        filters = [line.split('"')[1].split(",") for line in Path("game/export_presets.cfg")
                   .read_text().splitlines() if line.startswith("exclude_filter=")]
        self.assertEqual(len(filters), 3)
        for paths in filters:
            self.assertIn("cast/population/*", paths)

    def test_untracked_trial_and_swapped_mesh(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            cast = root / "game/cast"
            shutil.copytree("game/cast", cast)
            (root / "tools/characters").mkdir(parents=True)
            shutil.copyfile("tools/characters/cast.sha256", root / "tools/characters/cast.sha256")
            verify_public_cast(root)
            (cast / "adult0.res").write_bytes(b"unreviewed")
            with self.assertRaisesRegex(ValueError, "Unexpected public cast content"):
                verify_public_cast(root)
            (cast / "population").mkdir()
            (cast / "population/adult0.res").write_bytes(b"local")
            with self.assertRaisesRegex(ValueError, "Unexpected cast files"):
                verify_public_cast(root)

    def test_blocked_before_starting_godot(self):
        with patch("tools.stamp_export.subprocess.check_output", return_value=b""), \
                patch("tools.stamp_export.verify_public_cast", side_effect=ValueError("cast")), \
                patch("tools.stamp_export.subprocess.run") as run:
            for preset in ("Android", "Windows", "Linux"):
                with self.assertRaisesRegex(ValueError, "cast"):
                    export(preset, "unused")
            run.assert_not_called()
