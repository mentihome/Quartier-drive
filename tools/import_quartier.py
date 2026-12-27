#!/usr/bin/env python3
"""Convert an OSM XML extract and optional swissALTI3D grid to a 500m Godot map.
Run with system Python with GDAL bindings (Debian: python3-gdal).
"""
import argparse, json, math, pathlib, xml.etree.ElementTree as ET
from osgeo import ogr, osr, gdal

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--osm", required=True)
    p.add_argument("--east", type=float, required=True)
    p.add_argument("--north", type=float, required=True)
    p.add_argument("--terrain", help="51 x 51 raster, pixel centres at -250..250 m, EPSG:2056")
    p.add_argument("--name",required=True)
    p.add_argument("--output",default="game/world/quartier.json")
    args=p.parse_args()
    src=osr.SpatialReference(); src.ImportFromEPSG(4326)
    dst=osr.SpatialReference(); dst.ImportFromEPSG(2056)
    for s in (src,dst): s.SetAxisMappingStrategy(osr.OAMS_TRADITIONAL_GIS_ORDER)
    tr=osr.CoordinateTransformation(src,dst)
    root=ET.parse(args.osm).getroot()
    nodes={}
    for n in root.findall("node"):
        e,north,_=tr.TransformPoint(float(n.attrib['lon']),float(n.attrib['lat']))
        nodes[n.attrib['id']]=(e-args.east,args.north-north)
    clip=ogr.CreateGeometryFromWkt("POLYGON ((-250 -250,250 -250,250 250,-250 250,-250 -250))")
    out={"name":args.name,"size_m":500,"crs":"EPSG:2056","roads":[],"buildings":[],"spawn":[0,0],"sources":["© OpenStreetMap contributors, ODbL 1.0"]}
    def parts(g,kind):
        if g is None or g.IsEmpty(): return
        if g.GetGeometryName()==kind: yield g
        elif g.GetGeometryName().startswith("MULTI") or g.GetGeometryName()=="GEOMETRYCOLLECTION":
            for i in range(g.GetGeometryCount()): yield from parts(g.GetGeometryRef(i),kind)
    def coord(g):
        return [[round(g.GetX(i),2),round(g.GetY(i),2)] for i in range(g.GetPointCount())]
    for w in root.findall("way"):
        tags={t.attrib["k"]:t.attrib["v"] for t in w.findall("tag")}
        refs=[n.attrib["ref"] for n in w.findall("nd")]
        if len(refs)<2 or any(r not in nodes for r in refs): continue
        points=[nodes[r] for r in refs]
        if "building" in tags and len(refs)>3 and refs[0]==refs[-1]:
            ring=ogr.Geometry(ogr.wkbLinearRing)
            for x,z in points: ring.AddPoint_2D(x,z)
            poly=ogr.Geometry(ogr.wkbPolygon); poly.AddGeometry(ring)
            if not poly.IsValid(): poly=poly.MakeValid()
            for g in parts(poly.Intersection(clip),"POLYGON"):
                if g.GetArea()<4: continue
                try: height=float(tags.get("height",str(float(tags.get("building:levels","2"))*3+1)).split()[0])
                except ValueError: height=7
                out["buildings"].append({"points":coord(g.GetGeometryRef(0))[:-1],"height":round(max(2,min(35,height)),1)})
        if "highway" in tags and tags["highway"] not in ("proposed","construction","steps","platform"):
            line=ogr.Geometry(ogr.wkbLineString)
            for x,z in points: line.AddPoint_2D(x,z)
            width={"primary":7,"secondary":7,"tertiary":6,"residential":5,"service":3,"track":2.5,"footway":1.5,"path":1.2,"cycleway":1.8}.get(tags["highway"],4)
            for g in parts(line.Intersection(clip),"LINESTRING"):
                g.Segmentize(5)
                pts=coord(g)
                if len(pts)>1: out["roads"].append({"points":pts,"width":width,"type":tags["highway"]})
    drive=[p for road in out["roads"] if road["width"]>=3 for p in road["points"] if max(map(abs,p))<240]
    if drive: out["spawn"]=min(drive,key=lambda p:math.hypot(*p))
    if args.terrain:
        ds=gdal.Open(args.terrain)
        if (ds.RasterXSize,ds.RasterYSize)!=(51,51): raise ValueError("Expected 51 x 51 terrain grid")
        values=ds.GetRasterBand(1).ReadAsArray().astype(float)
        if not ((values>200)&(values<5000)).all(): raise ValueError("Missing or invalid terrain height")
        base=float(values[25,25])
        out["terrain"]={"spacing":10,"origin_height":base,"heights":[[round(v-base,2) for v in row] for row in values]}
        out["sources"].append("© swisstopo (swissALTI3D)")
    path=pathlib.Path(args.output); path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(out,ensure_ascii=False,separators=(",",":"))+"\n")
    print(f'{len(out["buildings"])} buildings; {len(out["roads"])} road parts; terrain={bool(args.terrain)}; saved {path}')
if __name__=="__main__": main()
