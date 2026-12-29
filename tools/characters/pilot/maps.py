"""Derive roughness from legacy specular intensity. No measured roughness is supplied."""
import sys
from pathlib import Path
from PIL import Image, ImageOps

source, output = map(Path, sys.argv[1:])
for part in ("body", "head"):
    for kind in ("color", "normal", "specular"):
        image = Image.open(source/f"m027_{part}_{kind}.tga").convert("RGB")
        if kind == "specular":
            image = image.convert("L").point(lambda x: max(86, 204 - x * 1.35))
            kind = "rough"
        if kind == "normal":
            r,g,b = image.split()
            image = Image.merge("RGB",(r, ImageOps.invert(g), b))
        for size in (2048,1024,512):
            scaled = image.resize((size,size), Image.Resampling.LANCZOS)
            if kind == "color":
                scaled.save(output/f"{size}_{part}_{kind}.jpg", quality=94, subsampling=0)
            else:
                scaled.save(output/f"{size}_{part}_{kind}.png", compress_level=2)
