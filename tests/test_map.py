import json, unittest
from pathlib import Path
class MapTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data=json.loads((Path(__file__).resolve().parents[1]/'game/world/quartier.json').read_text())
    def test_area(self):
        self.assertEqual(self.data['size_m'],500)
        for element in self.data['roads']+self.data['buildings']:
            for point in element['points']:
                self.assertEqual(len(point),2)
                self.assertTrue(all(-250.01<=v<=250.01 for v in point),point)
    def test_content(self):
        self.assertGreater(len(self.data['roads']),0)
        self.assertGreater(len(self.data['buildings']),0)
        self.assertTrue(all(b['height']>0 and len(b['points'])>=3 for b in self.data['buildings']))
        self.assertTrue(all(abs(v)<250 for v in self.data['spawn']))
    def test_terrain(self):
        grid=self.data['terrain']['heights']
        self.assertEqual(len(grid),51)
        self.assertTrue(all(len(row)==51 for row in grid))
        self.assertAlmostEqual(grid[25][25],0)
        self.assertGreater(max(map(max,grid))-min(map(min,grid)),1)
    def test_attribution(self):
        self.assertIn('OpenStreetMap',' '.join(self.data['sources']))
        self.assertIn('swisstopo',' '.join(self.data['sources']))
if __name__=='__main__': unittest.main()
