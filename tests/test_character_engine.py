import math
from pathlib import Path
import tempfile
import unittest

from tools.characters.motions import actions, expression
from tools.characters.prepare import assets, prepare


class CharacterEngine(unittest.TestCase):
    def test_mobility(self):
        adult = dict(actions(False, False, True, 28))
        child = dict(actions(False, False, False, 7))
        seated = dict(actions(True, False, False, 12))
        crawl = dict(actions(False, True, False, 1))
        self.assertTrue(set(crawl) <= set(adult))
        self.assertLess(child["Walk"], adult["Walk"])
        for clips in (adult, child):
            self.assertEqual(clips["Walk"] % 4, 0)
            self.assertEqual(3 * clips["Run"] % 20, 0)
        self.assertNotIn("Grill", child)
        self.assertNotIn("Jump", seated)
        self.assertNotIn("Carry", crawl)
        for name, frames in adult.items():
            self.assertEqual(frames % 2, 0, name)

    def test_expressions_loop(self):
        for name in ("Talk", "Smile", "Concern"):
            start, middle, end = [expression(name, t, 0.5) for t in (0, .2, 1)]
            self.assertNotEqual(middle, start)
            for bone in start:
                self.assertLess(math.dist(start[bone], end[bone]), 1e-8)

    def test_speech_has_pause_and_varying_jaw_opening(self):
        openings = [-expression("Talk", i / 32, .5)["Jaw"][2] for i in range(33)]
        self.assertEqual(openings[15:17], [0, 0])
        self.assertGreater(max(openings[:15]), max(openings[17:]))
        self.assertGreater(max(openings[17:]), .007)
        self.assertLessEqual(max(openings), .011)

    def test_private_data_is_not_copied(self):
        with tempfile.TemporaryDirectory() as tmp:
            checkout = Path(tmp) / "checkout"
            source = checkout / "makehuman/data"
            destination = Path(tmp) / "local"
            for name in assets():
                path = source / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(b"fixture")
            (checkout / "LICENSE.ASSETS.md").write_text("license")
            (source / "portrait.jpg").touch()
            prepare(checkout, destination)
            self.assertFalse((destination / "data/portrait.jpg").exists())
            self.assertTrue((destination / "data/CC0.md").exists())

    def test_minimal_description(self):
        from tools.characters.description import complete

        profile = complete(dict(years=23, clothing="Karobluse, Jeans und Brille",
                                build="kräftig", skills="Rasen mähen"))
        self.assertEqual(profile["pattern"], "check")
        self.assertEqual(profile["activity"], "Garden")
        self.assertEqual(profile["accessory"], "glasses")
        self.assertTrue(profile["assumptions"])
        self.assertNotEqual(complete(dict(years=8, favorites="Grill"))["activity"], "Grill")
        self.assertEqual(complete(dict(years=26, activity="Craft", skills="Tanzen"))["activity"], "Craft")

    def test_registered_landmarks(self):
        try:
            import numpy as np
        except ImportError:
            self.skipTest("Landmark check requires Blender NumPy")
        from tools.characters.sculpt import fit_front

        plain = np.full((300,300,3),180)
        self.assertEqual(fit_front(plain), {})
        for distance, sign in [(45,-1),(55,1)]:
            image = plain.copy()
            for x in (150-distance,150+distance):
                image[131:141,x-6:x+6]=28
            self.assertGreater(sign*fit_front(image)["eye_spacing"],0)

    def test_synthetic_roster(self):
        import json
        from tools.characters.fixture_cast import create
        from tools.characters.private_cast import ROLES
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            bindings = create(directory, True)
            self.assertEqual(set(bindings), set(ROLES))
            self.assertEqual(len(set(bindings.values())), 12)
            for role, slot in bindings.items():
                profile = json.loads((directory / "profiles" / f"{slot}.json").read_text())
                self.assertEqual(profile["years"] >= 18, role.startswith("adult"))
                self.assertEqual(profile.get("mobility") == "wheel", role == "child0")
                self.assertFalse(profile["auto"])
