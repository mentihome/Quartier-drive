"""Check a prepared fixture before subdivision, e.g. from tools/characters:

blender -b --disable-autoexec --python-exit-code 1 -P check_hands.py -- /path/to/atelier 42
"""
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from base import F, V, reference, tag


def lengths(points):
    return np.linalg.norm(points - np.roll(points, 1, axis=1), axis=2)


# Use the unmodified rest pose for selection so displaced vertices cannot
# drop out of the test. Compare edges, allowing smooth changes in hand depth.
quads = np.asarray(F["body"])
for side in (-1, 1):
    hand = reference[:, 0] * side > .44
    faces = quads[hand[quads].all(axis=1)]
    assert len(faces) > 100, "Missing hand geometry"
    delta = np.abs(lengths(V[faces]) - lengths(reference[faces]))
    peak = float(delta.max()) * 1000
    print("HAND", tag, side, len(faces), peak, "mm")
    assert peak < 2., "Edge discontinuity in the fingers"
