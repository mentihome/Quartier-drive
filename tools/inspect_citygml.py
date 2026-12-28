"""Private CityGML review. No addresses, IDs, absolute coordinates or automatic map edits."""
import argparse
from collections import Counter
import json
import math
import os
from pathlib import Path
import statistics
from xml.etree import ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
TYPES = {"RoofSurface": "roof", "WallSurface": "wall", "GroundSurface": "ground"}


def read_clip(source):
    if zipfile.is_zipfile(source):
        with zipfile.ZipFile(source) as archive:
            files = [f for f in archive.infolist() if f.filename.lower().endswith((".gml", ".citygml"))]
            if len(files) != 1 or files[0].file_size > 128 * 1024 * 1024:
                raise ValueError("Expected one regional GML extract up to 128 MiB")
            data = archive.read(files[0])
    else:
        if source.stat().st_size > 128 * 1024 * 1024:
            raise ValueError("Expected a regional extract")
        data = source.read_bytes()
    if b"<!DOCTYPE" in data.replace(b"\x00", b"").upper():
        raise ValueError("DTD not supported")
    return ET.fromstring(data)


def terrain_height(terrain, x, z):
    # Same two triangles per grid square as main._source_height.
    rows = terrain["heights"]
    def axis(coord, count):
        grid = coord / terrain["spacing"] + (count-1)/2
        if not 0 <= grid <= count-1:
            raise ValueError("Outside terrain")
        index = min(int(grid), count-2)
        return index, grid-index
    i, u = axis(x, len(rows[0]))
    j, v = axis(z, len(rows))
    a, b = rows[j][i:i+2]
    c, d = rows[j+1][i:i+2]
    if u+v <= 1:
        return a+(b-a)*u+(c-a)*v
    return d+(c-d)*(1-u)+(b-d)*(1-v)


def ring_points(ring, east, north, altitude):
    points = []
    for elem in ring.iter():
        if elem.tag.split("}")[-1] not in ("posList", "pos"):
            continue
        values = [float(x) for x in (elem.text or "").split()]
        if elem.get("srsDimension", "3") != "3" or len(values)%3 or not all(map(math.isfinite, values)):
            raise ValueError("Expected finite 3D coordinates")
        for e,n,h in zip(values[::3], values[1::3], values[2::3]):
            points.append((e-east, h-altitude, north-n))
    if len(points)<4 or points[0]!=points[-1] or len(set(points))<3:
        raise ValueError("Incomplete linear ring")
    return points[:-1]


def convert(root, terrain, east, north):
    if not all(math.isfinite(n) for n in (east, north)):
        raise ValueError("Invalid map origin")
    systems = {e.get("srsName") for e in root.iter() if e.get("srsName")}
    if not systems or any(not s.endswith((":2056", "/2056")) for s in systems):
        raise ValueError("Review CRS first. Expected EPSG:2056")
    objects = []
    counts = Counter()
    for member in root.findall(".//{*}cityObjectMember"):
        counts["members"] += 1
        surfaces = []
        residuals = []
        outside = False
        for boundary in member.iter():
            kind = TYPES.get(boundary.tag.split("}")[-1])
            if kind is None:
                continue
            for poly in boundary.findall(".//{*}Polygon"):
                exterior = poly.find("./{*}exterior/{*}LinearRing")
                if exterior is None:
                    raise ValueError("Unsupported exterior or unresolved reference")
                rings = [exterior] + poly.findall("./{*}interior/{*}LinearRing")
                local = [ring_points(r, east, north, terrain["origin_height"]) for r in rings]
                for x,y,z in local[0]:
                    if max(abs(x),abs(z))>250:
                        outside = True
                    elif kind=="ground":
                        residuals.append(y-terrain_height(terrain,x,z))
                surfaces.append({"type":kind, "rings":local})
        if outside:
            counts["boundary_or_outside"] += 1
        elif set(s["type"] for s in surfaces)!=set(TYPES.values()):
            counts["incomplete"] += 1
        else:
            counts.update(s["type"] for s in surfaces)
            objects.append({"ground_delta_m":round(statistics.median(residuals),3),
                            "surfaces":surfaces})
    if not objects:
        raise ValueError("No complete surface sets in the map. Check origin, surface labels and references")
    return {"source":"© swisstopo, swissBUILDINGS3D 3.0 Beta","counts":counts,"objects":objects}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("clip", type=Path)
    parser.add_argument("origin", type=Path, help="Local JSON with east and north in LV95 metres")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    if args.output.resolve().is_relative_to(ROOT):
        parser.error("Keep the private geometry outside the repository")
    terrain = json.loads((ROOT/"game/world/quartier.json").read_text())["terrain"]
    origin = json.loads(args.origin.read_text())
    result = convert(read_clip(args.clip),terrain,origin["east"],origin["north"])
    with os.fdopen(os.open(args.output, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600), "w") as stream:
        json.dump(result,stream,separators=(",",":"),allow_nan=False)
    print("Review only",len(result["objects"]),result["counts"])


if __name__=="__main__":
    main()
