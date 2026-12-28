import numpy as np, json, collections
from cast import *

V = []
F = collections.defaultdict(list)
for l in open(D + "3dobjs/base.obj"):
    if l.startswith("v "):
        V.append(list(map(float, l.split()[1:])))
    if l.startswith("g "):
        g = l.split()[1]
    if l.startswith("f "):
        F[g].append([int(p.split("/")[0]) - 1 for p in l.split()[1:]])
V = np.array(V)
for t, w in [
    ("macrodetails/caucasian-male-young", 1),
    ("macrodetails/universal-male-young-averagemuscle-maxweight", 0.49),
    ("macrodetails/universal-male-young-maxmuscle-maxweight", 0.32),
    ("macrodetails/universal-male-young-maxmuscle-averageweight", 0.19),
    ("head/head-square", 0.27),
    ("head/head-fat-incr", 0.23),
]:
    a = np.loadtxt(D + "targets/" + t + ".target")
    V[a[:, 0].astype(int)] += a[:, 1:] * w
V = V[:, [0, 2, 1]] * [1, -1, 1]
V[:, 2] -= V[:, 2].min()
V *= 1.81 / V[:, 2].max()
S = json.load(open(D + "rigs/default.mhskel"))


def joint(b, k="head"):
    return V[S["joints"][S["bones"][b][k]]].mean(0)


reference = V.copy()
if not stocky:
    raw = np.array(
        [
            list(map(float, l.split()[1:]))
            for l in open(D + "3dobjs/base.obj")
            if l.startswith("v ")
        ]
    )
    gender = "female" if female else "male"
    for era, k in [("young", age), ("child", 1 - age)]:
        for m, w in [("caucasian-", 1), ("universal-", 1 - bulk), ("heavy", bulk)]:
            path = (
                "caucasian-" + gender + "-" + era
                if m.startswith("cau")
                else "universal-"
                + gender
                + "-"
                + era
                + "-averagemuscle-"
                + ("maxweight" if m == "heavy" else "averageweight")
            )
            if not k or not w:
                continue
            import warnings

            with warnings.catch_warnings():
                warnings.simplefilter("ignore", UserWarning)
                a = np.loadtxt(D + "targets/macrodetails/" + path + ".target")
            if a.size:
                raw[a[:, 0].astype(int)] += a[:, 1:] * w * k
    V = raw[:, [0, 2, 1]] * [1, -1, 1]
    V[:, 2] -= V[:, 2].min()
    # Retarget proportions to garment landmarks
    markers = [
        "foot.L",
        "lowerleg01.L",
        "upperleg01.L",
        "spine02",
        "upperarm01.L",
        "neck01",
        "eye.L",
    ]
    z = np.array([joint(b)[2] for b in markers])
    ex = joint("eye.L")
    V[:, 2] = np.interp(
        V[:, 2],
        [0, *z, V[:, 2].max()],
        [0, 0.10, 0.541, 0.973, 1.201, 1.446, 1.552, 1.689, 1.81],
    )
    V[:, :2] *= 1.55 / z[-2]
    p = joint("eye.L")
    a = np.clip((V[:, 2] - 1.51) / 0.08, 0, 1)
    V[:, 1] += a * (-0.132 - p[1])
    V[:, 0] *= 1 + a * (0.030 / p[0] - 1)
    # Keep hand/arm and shoe alignment
    w = np.clip((abs(reference[:, 0]) - 0.16) / 0.16, 0, 1) * (reference[:, 2] > 1)
    # Fingertips in the rest pose cross the 1 m plane. Keep the entire
    # hand aligned with the wrist, without extending the mask to the hips.
    w = np.maximum(w, np.clip((abs(reference[:, 0]) - 0.34) / 0.10, 0, 1))
    w = np.maximum(w, np.clip((0.68 - reference[:, 2]) / 0.52, 0, 1))
    V = V * (1 - w[:, None]) + reference * w[:, None]
for path, k in [
    ("chin/chin-width-" + ("incr" if jaw > 0 else "decr"), abs(jaw)),
    ("nose/nose-width2-incr", nose),
    ("head/head-round", 0.12 + 0.18 * (1 - age)),
    ("chin/chin-prominent-incr", 0.11 if stocky else 0.02),
]:
    a = np.loadtxt(D + "targets/" + path + ".target")
    V[a[:, 0].astype(int)] += a[:, [1, 3, 2]] * [0.1, -0.1, 0.1] * k
# increase midsection softness
V[:, 0] *= 1 + (0.16 * bulk - 0.046) * np.exp(-(((V[:, 2] - 1.135) / 0.185) ** 2)) * (
    abs(V[:, 0]) < 0.21
)
V[:, 1] -= (0.025 * bulk) * np.exp(-(((V[:, 2] - 1.14) / 0.18) ** 2)) * (V[:, 1] < 0)
if not stocky:
    f = np.clip((reference[:, 2] - 1.51) / 0.06, 0, 1)[:, None]
    V = V * (1 - 0.44 * f) + 0.44 * f * reference
# Fit eye socket area to shared eyeballs while preserving face-specific brow and nose
r = np.exp(
    -(((abs(reference[:, 0]) - 0.03) / 0.029) ** 4)
    - ((reference[:, 2] - 1.689) / 0.022) ** 4
) * (reference[:, 1] < -0.105)
V[:, 1] += r * (reference[:, 1] - V[:, 1]) * 0.97
if age < 0.5:
    V[:, 1] += (
        np.exp(-(((V[:, 2] - 1.646) / 0.018) ** 2) - (V[:, 0] / 0.016) ** 2) * 0.009
    )
    V[:, 0] *= 1 + 0.08 * np.exp(-(((V[:, 2] - 1.646) / 0.04) ** 2))

V[:, 1] -= (
    float(profile.get("projection", 0))
    * np.exp(-(((V[:, 2] - 1.647) / 0.014) ** 2) - (V[:, 0] / 0.013) ** 2)
    * (V[:, 1] < -0.14)
)

from sculpt import sculpt

sculpt(V, profile, D)
