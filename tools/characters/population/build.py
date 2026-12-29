"""Offline, reproducible batch build. Only pinned, fictional donors are allowed."""
import argparse
import hashlib
import json
import os
from pathlib import Path
from random import Random
import subprocess

ROOT = Path(__file__).resolve().parent
GAME = ROOT.parents[2] / 'game'


def verify(folder):
    for row in (ROOT/'sources.sha256').read_text().splitlines():
        digest, name = row.split()
        if hashlib.sha256((folder / name).read_bytes()).hexdigest() != digest:
            raise ValueError(f'Unexpected source: {name}')


def cast(seed=None):
    profiles = json.loads((ROOT/'people.json').read_text())
    assert [p['id'] for p in profiles] == [f'adult{i}' for i in range(6)]
    if seed is None:
        return profiles
    rng = Random(seed)
    for p in profiles:
        # Keep role, outfit cut, age bracket and hair geometry compatible.
        p['years'] += rng.randint(-4,4)
        for field in ('build','height','jaw'):
            p[field] = round(p[field]*rng.uniform(.972,1.028),3)
        p['gait'] = rng.choice(('brisk','grounded','measured'))
        p['skin'] = [round(min(1.1,v*rng.uniform(.94,1.04)),3) for v in p['skin']]
        p['outfit'] = rng.choice([x['outfit'] for x in profiles])
        if p['gear'] in ('studs','brooch','none'):
            p['gear'] = rng.choice(('studs','brooch','none'))
        if p['years']>60:
            p['hair'] = rng.choice(('silver','umber'))
    return profiles


def build(base, donors, dest, seed):
    from maps import map_set
    from finish import finish
    if dest==GAME or GAME in dest.parents:
        raise ValueError('Keep authoring sources outside game/')
    ref=base/'runtime/41.json'
    if json.loads(ref.read_text())['name']!='Test A':
        raise ValueError('Requires the synthetic MakeHuman Test A fixture')
    verify(donors)
    dest.mkdir(parents=True)
    people = cast(seed)
    roster=dest/'people.json'
    roster.write_text(json.dumps(people,indent=2))
    for person in people:
        map_set(donors/person['asset'],dest/'materials'/person['id'],person)
    finish(dest/'materials',roster)
    actors=dest/'actors'
    for person in people:
        subprocess.run(['blender','-b','-t','2','--factory-startup','-noaudio','--disable-autoexec',
                        base/'source/41.blend','--python-exit-code','1','--python',ROOT/'generate.py',
                        '--',donors,dest/'materials',actors,roster,person['id']],check=True)
    subprocess.run(["node",ROOT/"distance.mjs",actors,actors],check=True)
    result=subprocess.run([os.environ.get('GODOT','godot'),'--headless','--path',GAME,
                    '-s',ROOT.parent/'bundle_public.gd','--quit-after','100'],check=True,
                   env=dict(os.environ,SYNTHETIC_RUNTIME=str(actors),POPULATION_BASE=str(ref)),
                   capture_output=True,text=True)
    print(result.stdout,result.stderr)
    if result.stdout.count('PACKED ')!=18 or 'ERROR:' in result.stderr:
        raise RuntimeError('Incomplete scene pack')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ('base','donors','dest'):
        parser.add_argument(key, type=lambda s:Path(s).resolve())
    parser.add_argument('--seed',type=int)
    build(**vars(parser.parse_args()))
