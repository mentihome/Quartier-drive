import json
from pathlib import Path
import tempfile
import unittest
import zipfile
from xml.etree import ElementTree as ET

from tools.inspect_citygml import convert, read_clip, terrain_height


class PrivateGeometry(unittest.TestCase):
    terrain = {"spacing":10, "heights":[[0,1,2],[1,2,3],[2,3,5]], "origin_height":50}

    def fixture(self):
        surfaces = []
        for tag, coords in [
            ("RoofSurface","100 200 56 105 200 57 105 195 57 100 200 56"),
            ("GroundSurface","100 200 52 105 200 52 105 195 52 100 200 52"),
            ("WallSurface","100 200 52 105 200 52 105 200 57 100 200 52"),
        ]:
            surfaces.append(f"<{tag}><Polygon><exterior><LinearRing><posList>{coords}</posList>"
                            f"</LinearRing></exterior></Polygon></{tag}>")
        return ('<CityModel xmlns="urn:test" srsName="EPSG:2056"><cityObjectMember id="private-id">'
                + "".join(surfaces) + "</cityObjectMember></CityModel>")

    def test_zip_and_axes(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "sample.zip")
            with zipfile.ZipFile(path,"w") as z:
                z.writestr("data/sample.gml",self.fixture())
            data = convert(read_clip(path), self.terrain,100,200)
        self.assertEqual(data["counts"]["roof"],1)
        building = data["objects"][0]
        self.assertEqual(building["surfaces"][0]["rings"][0][2],(5,7,5))
        self.assertEqual(building["ground_delta_m"],-.5)
        self.assertNotIn("private-id",json.dumps(data))
        self.assertEqual(terrain_height(self.terrain,7.5,7.5),4.)

    def test_reject_wrong_crs_ring_and_origin(self):
        for old,new in [("2056","4326"),("195 57 100 200 56","195 57 100 201 56")]:
            with self.assertRaises(ValueError):
                convert(ET.fromstring(self.fixture().replace(old,new)),self.terrain,100,200)
        with self.assertRaises(ValueError):
            convert(ET.fromstring(self.fixture()),self.terrain,1000,2000)

    def test_retains_inner_ring_and_supports_separate_positions(self):
        hole = "<interior><LinearRing>" + "".join(
            f"<pos>{p}</pos>" for p in ("101 199.8 56.2","102 199.8 56.4",
                                          "102 199 56.4","101 199.8 56.2")
        ) + "</LinearRing></interior>"
        xml = self.fixture().replace("</exterior>", "</exterior>"+hole, 1)
        data = convert(ET.fromstring(xml), self.terrain,100,200)
        roof = data["objects"][0]["surfaces"][0]
        self.assertEqual(len(roof["rings"]),2)
        self.assertEqual(len(roof["rings"][1]),3)

    def test_ambiguous_archive_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "sample.zip")
            with zipfile.ZipFile(path,"w") as z:
                z.writestr("a.gml",self.fixture())
                z.writestr("b.gml",self.fixture())
            with self.assertRaises(ValueError):
                read_clip(path)
