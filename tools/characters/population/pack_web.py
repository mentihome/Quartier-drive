"""Build the data pack for the existing single-threaded 4.8 Web template."""
import os
from pathlib import Path
import re
import subprocess
import sys

def pack(target):
    game=Path(__file__).resolve().parents[3]/"game"
    cfg=game/"export_presets.cfg"
    original=cfg.read_bytes()
    preset=original.decode().split('[preset.0.options]')[0]
    # Follow the shared privacy filters. Keep the photographic close-up
    # tier for local desktop only. Do not alter platform release presets.
    assert "world/private_*" in preset and "private/*" in preset
    assert "Android" in preset and "Population QA" not in original.decode()
    key=max(map(int,re.findall(r"\[preset\.(\d+)\]", original.decode())))+1
    preset=preset.replace("preset.0",f"preset.{key}").replace('name="Android"','name="Population QA"')
    preset=preset.replace('platform="Android"','platform="Web"').replace('exclude_filter="','exclude_filter="cast/population/adult?.res,')
    preset=preset.replace('quartier-drive.apk','index.html')
    added=original+b'\n'+preset.encode()+f'\n[preset.{key}.options]\nvariant/thread_support=false\n'.encode()
    assert len(list((game/'cast/population').glob('adult?_*.res')))==12
    with cfg.open('ab') as f:
        f.write(added[len(original):])
    try:
        subprocess.run([os.environ.get("GODOT","godot"),"--headless","--path",str(game),
                        "--export-pack","Population QA",str(target)], check=True)
    finally:
        if cfg.read_bytes()==added:
            cfg.write_bytes(original)
        else:
            raise RuntimeError("Concurrent preset changes. Check the temporary Population QA preset.")

if __name__=="__main__":
    pack(Path(sys.argv[1]).resolve())
