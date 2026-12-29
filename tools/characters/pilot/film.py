"""Synchronise full game frames without cutting or rescaling the two views."""
from pathlib import Path
import subprocess
import sys
import tempfile

root, output = map(Path, sys.argv[1:])
# Shoulder camera, complete scripted walk, second casting for C00, blue kit.
sections = [("camera", 0, 60), ("route", 0, 400), ("catch", 0, 46), ("camera", 100, 112)]
with tempfile.TemporaryDirectory() as tmp:
    command = ["ffmpeg", "-loglevel", "error", "-n"]
    for column in ["before", "after"]:
        dest = Path(tmp) / column
        dest.mkdir()
        index = 0
        for scene, start, end in sections:
            for frame in range(start, end):
                path = root / column / scene / "frames" / f"{frame:04d}.png"
                (dest / f"{index:04d}.png").symlink_to(path.resolve(strict=True))
                index += 1
        command.extend(["-threads", "1", "-framerate", "20", "-i", str(dest / "%04d.png")])
    command.extend(["-filter_complex_threads", "1", "-filter_complex",
        "[0:v][1:v]hstack=inputs=2,pad=1920:588:0:48:color=0x141d23,"
        "drawtext=font=DejaVuSans:text='01   BISHER':fontcolor=white:fontsize=20:x=22:y=14,"
        "drawtext=font=DejaVuSans:text='02   PILOT    /    ROCKETBOX':fontcolor=0xfcd396:fontsize=20:x=982:y=14",
        "-an","-c:v","libx264","-threads","2","-pix_fmt","yuv420p","-crf","23",
        "-movflags","+faststart", str(output)])
    subprocess.run(command, check=True)
