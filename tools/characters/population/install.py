"""Bake the exact reviewed fictional GLBs into one existing Godot project."""
from pathlib import Path
import hashlib
import os
import subprocess
import sys

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[2] / 'game'


def install(folder):
    for row in (HERE/'reviewed.sha256').read_text().splitlines():
        digest, name = row.split()
        if hashlib.sha256((folder/name).read_bytes()).hexdigest() != digest:
            raise ValueError(f"Unexpected reviewed file: {name}")
    check = [os.environ.get('GODOT','godot'),'--headless','--path',GAME,'--quit-after','100','-s']
    env=dict(os.environ, SYNTHETIC_RUNTIME=str(folder), POPULATION_BASE=str(folder/'stride.json'))
    for script, result in ((HERE.parent/'bundle_public.gd','PACKED adult5'),(HERE/'validate.gd','RESIDENT CHECKS 378')):
        run=subprocess.run([*check,script],env=env,capture_output=True,check=True,text=True)
        print(run.stdout,run.stderr)
        if result not in run.stdout or 'ERROR:' in run.stderr:
            raise RuntimeError('Godot resident check failed')


if __name__=='__main__':
    install(Path(sys.argv[1]).resolve())
