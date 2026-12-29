import importlib.util
import json
from pathlib import Path
import unittest

SRC = Path(__file__).resolve().parents[1] / "tools/characters/population"
spec = importlib.util.spec_from_file_location("population_build", SRC / "build.py")
build = importlib.util.module_from_spec(spec)
spec.loader.exec_module(build)


class ResidentRoster(unittest.TestCase):
    def test_seed_is_reproducible(self):
        self.assertEqual(build.cast(91), build.cast(91))
        self.assertNotEqual(build.cast(12), build.cast(91))
        self.assertEqual(build.cast(), json.loads((SRC / "people.json").read_text()))

    def test_donors_match_manifest_and_roles(self):
        identities = [p["asset"] for p in build.cast()]
        self.assertEqual(len(set(identities)), 6)
        manifest = (SRC / "sources.sha256").read_text().splitlines()
        meshes = sorted(row.split()[1] for row in manifest if row.endswith(".fbx"))
        self.assertEqual(meshes, sorted(f"{d}/{d}.fbx" for d in identities))
        for seed in range(50):
            profiles = build.cast(seed)
            self.assertEqual([p["asset"] for p in profiles], identities)
            self.assertEqual([p["id"] for p in profiles], [f"adult{i}" for i in range(6)])
            for p in profiles:
                self.assertGreaterEqual(p["years"], 18)
                self.assertIn(p["gait"], ("measured", "grounded", "brisk"))
                self.assertTrue(1.48 < p["height"] < 1.98)
                self.assertNotIn("name", p)
                self.assertNotIn("photo", p)
