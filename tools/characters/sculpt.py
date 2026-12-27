"""Signed local morph weights and normalised frontal landmark measurements."""


TARGETS = {
    "cheek": "cheek/{}-cheek-volume-incr",
    "malar": "cheek/{}-cheek-bones-incr",
    "ear": "ears/{}-ear-scale-incr",
    "aperture": "eyes/{}-eye-height2-incr",
    "brow": "eyebrows/eyebrows-angle-up",
    "mouth": "mouth/mouth-scale-horiz-incr",
    "lip": "mouth/mouth-upperlip-volume-incr",
    "lower": "mouth/mouth-lowerlip-volume-incr",
    "corner": "mouth/mouth-angles-up",
    "square": "head/head-square",
}


def targets():
    for key, pattern in TARGETS.items():
        for side in ("l", "r") if "{}" in pattern else ("",):
            yield key, "targets/" + pattern.format(side) + ".target"


def fit_front(a):
    import numpy as np
    # Dark weighted centres within a registered, tightly cropped frontal view.
    # Reject low contrast or strongly asymmetric pairs (occlusion, turned head).
    lum = a.astype(float).mean(axis=2)
    y, x = np.indices(lum.shape) / np.array(lum.shape)[:, None, None]

    def point(cx):
        mask = (abs(x - cx) < 0.079) & (abs(y - 0.453) < 0.037)
        if not mask.any():
            return None
        lo, hi = np.percentile(lum[mask], [8, 70])
        if hi - lo < 23:
            return None
        w = np.where(mask, np.maximum(0, hi - lum) ** 3, 0)
        return np.array([(w * x).sum(), (w * y).sum()]) / w.sum()

    l, r = point(0.337), point(0.663)
    if l is None or r is None or abs(l[1] - r[1]) > 0.029:
        return {}
    gap = r[0] - l[0]
    if not 0.258 < gap < 0.395:
        return {}
    return {"eye_spacing": float(np.clip((gap - 0.326) * 0.084, -0.005, 0.005))}


def sculpt(vertices, profile, folder):
    import numpy as np
    for key, path in targets():
        factor = float(np.clip(profile.get(key, 0), -0.8, 0.8))
        if not factor:
            continue
        a = np.loadtxt(folder + path)
        vertices[a[:, 0].astype(int)] += a[:, [1, 3, 2]] * [0.1, -0.1, 0.1] * factor
