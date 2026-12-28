import bpy as B, sys, os, random
from math import *
from mathutils import Vector as Vec, Quaternion as Q
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from base import *
import portrait
from motions import actions, expression, bounce, accent

random.seed(8)
B.ops.wm.read_factory_settings(use_empty=True)
sc = B.context.scene
sc.render.fps = 24
rig_scale = height / (1.8 + 0.27 * (head - 1))
sc.frame_start = 1
arm = B.data.armatures.new("Biped")
rig = B.data.objects.new("Biped", arm)
sc.collection.objects.link(rig)
B.context.view_layer.objects.active = rig
rig.select_set(True)
B.ops.object.mode_set(mode="EDIT")
bones = arm.edit_bones
W = collections.defaultdict(lambda: collections.defaultdict(float))


def reduce(b):
    if b.startswith(("upperarm", "lowerarm", "upperleg", "lowerleg")):
        return b.replace("02", "01")
    if b.startswith(("wrist", "foot", "finger", "spine")) or b == "root":
        return b
    return (
        reduce(S["bones"][b]["parent"])
        if b.startswith(
            ("clavicle", "shoulder", "pelvis", "breast", "metacarpal", "toe")
        )
        else "head"
    )


for b, weights in json.load(open(D + "rigs/default_weights.mhw"))["weights"].items():
    for i, w in weights:
        W[i][reduce(b)] += w
parents = {}
for b, d in S["bones"].items():
    if reduce(b) != b:
        continue
    e = bones.new(b)
    e.head = joint(b)
    e.tail = joint(
        b.replace("01", "02") if b.startswith(("upper", "lower")) else b, "tail"
    )
    if d["parent"]:
        parents[b] = reduce(d["parent"])
parents["head"] = "spine01"
for b, p in parents.items():
    bones[b].parent = bones[p]
for b in (
    ["Frame", "WheelL", "WheelR"] if chair else ["Tongs", "Wing", "Barbecue", "Box"]
):
    e = bones.new(b)
    e.head = (0, 0, 0)
    e.tail = (0, 0.1, 0)
    if b.startswith("Wheel"):
        e.head = (0.296 if b == "WheelL" else -0.296, 0.016, 0.325)
        e.tail = e.head + Vec((0, 0.1, 0))
for b in ["Jaw", "Cheeks", "Brow", "Blink"]:
    e = bones.new(b)
    e.head = (0, -0.08, 1.63 if b != "Brow" else 1.70)
    e.tail = e.head + Vec((0, 0, 0.02))
    e.parent = bones["head"]
    parents[b] = "head"
B.ops.object.mode_set(mode="OBJECT")
mat = B.data.materials.new("Dyed cotton and skin")
mat.use_nodes = True
nt = mat.node_tree
shader = nt.nodes.get("Principled BSDF")
shader.inputs["Roughness"].default_value = 0.81
node = nt.nodes.new("ShaderNodeVertexColor")
node.layer_name = "Tint"
nt.links.new(node.outputs[0], shader.inputs[0])


def rgb(c):
    return (
        np.array([int(c[i : i + 2], 16) / 255 for i in (0, 2, 4)]) ** 2.2
        if type(c) == str
        else c
    )


def mesh(name, vs, fs, cs, ws):
    m = B.data.meshes.new(name)
    coords = np.array(vs)
    if name not in ("Mobility", "Kitchen", "Fastening"):
        z = coords[:, 2]
        x = coords[:, 0]
        # Raise mouth corners and the adjoining cheek, including facial hair.
        corner = np.exp(-((abs(x)-.024)/.014)**2 - ((z-1.618)/.018)**2)
        z += (.0032 + .0007*np.sign(x)) * corner * (coords[:,1] < -.128)
        socket = np.exp(
            -(((abs(x) - 0.030) / 0.026) ** 4) - ((z - 1.69) / 0.031) ** 4
        ) * (coords[:, 1] < -0.098)
        coords[:, 0] += socket * np.sign(x) * float(profile.get("eye_spacing", 0))
        f = np.clip((z - 1.505) / 0.064, 0, 1)
        coords[:, 0] *= 1 + f * (head * profile.get("face_width", 1) - 1)
        coords[:, 1] += (coords[:, 1] + 0.05) * f * (head - 1)
        coords[:, 2] += np.maximum(0, z - 1.53) * (head - 1)
    m.from_pydata(coords.tolist(), [], fs)
    m.update()
    o = B.data.objects.new(name, m)
    sc.collection.objects.link(o)
    m.materials.append(mat)
    for b in arm.bones:
        o.vertex_groups.new(name=b.name)
    for i, c in enumerate(cs):
        w = ws[i]
        w = {w: 1} if isinstance(w, str) else w
        if name == "Henley" and coords[i, 1] < -0.114:
            x, y, z = vs[i]
            x = abs(x)
            influence = {
                "Blink": (
                    exp(-(((z - 1.694) / 0.0045) ** 2) - ((x - 0.03) / 0.014) ** 4)
                    if y < -0.14 and z > 1.689
                    else 0
                ),
                "Jaw": 0.85 * exp(-(((z - 1.597) / 0.021) ** 2) - (x / 0.048) ** 4),
                "Cheeks": 0.96
                * exp(-(((z - 1.617) / 0.012) ** 2) - ((x - 0.024) / 0.014) ** 2),
                "Brow": 0.85
                * exp(-(((z - 1.71) / 0.012) ** 2) - ((x - 0.034) / 0.029) ** 2),
            }
            maximum = max(influence.values())
            if maximum > 0.02:
                w = {k: v * (1 - maximum) for k, v in w.items()}
                w[max(influence, key=influence.get)] = maximum
        top = sorted(w.items(), key=lambda a: -a[1])[:4]
        for b, v in top:
            (o.vertex_groups.get(b) or o.vertex_groups.new(name=b)).add(
                [i], v / sum(u for _, u in top), "REPLACE"
            )
    col = m.color_attributes.new(name="Tint", type="BYTE_COLOR", domain="POINT")
    for i, c in enumerate(cs):
        col.data[i].color = (*rgb(c), 1)
    import bmesh

    bm = bmesh.new()
    bm.from_mesh(m)
    bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=0.00005)
    bm.to_mesh(m)
    bm.free()
    for f in m.polygons:
        f.use_smooth = True
    if name in ("Henley", "Denim"):
        B.context.view_layer.objects.active = o
        smooth = o.modifiers.new("Tailoring", "SUBSURF")
        smooth.levels = 1
        B.ops.object.modifier_apply(modifier=smooth.name)
        # Drape after subdivision to keep the folds continuous across quad boundaries.
        normals = [v.normal.copy() for v in m.vertices]
        for vertex in m.vertices:
            x, y, z = vertex.co
            if name == "Denim":
                weight = 0.0035 * exp(-(((z - 0.79) / 0.24) ** 2))
                fold = sin(92 * x + 11 * z) + 0.48 * sin(175 * z + 39 * abs(x))
            elif 1.025 < z < 1.345 and abs(x) < 0.21:
                weight = 0.006 * exp(-(((z - 1.119) / 0.107) ** 2)) * (0.62 + 0.38 * sin(19*x + 3*z))
                fold = sin(106 * z + 4 * sin(17 * x) + 28 * abs(x)) + 0.46 * sin(
                    191 * z + 35 * x
                )
            elif outfit != "tank" and 1.35 < z < 1.51 and 0.175 < abs(x) < 0.29:
                # A fan of tension folds running out from the armhole.
                weight = 0.0033 * exp(-((abs(x)-0.228)/0.043)**2 - ((z-1.425)/0.065)**2)
                fold = sin(145*z - 55*abs(x) + 9*y) + 0.36*sin(204*z + 102*abs(x))
            else:
                continue
            vertex.co += normals[vertex.index] * (weight * (fold + 0.6))
        m.update()
        # Dye the rib on the continuous subdivided mesh, avoiding seams
        # between independently raised strips on the neckline triangles.
        if name == "Henley" and outfit != "tank":
            tint = m.color_attributes["Tint"]
            for vertex in m.vertices:
                x, y, z = vertex.co
                # Repaint the interpolated edge after subdivision. A single
                # continuous colour boundary follows the lower neckline.
                if abs(x) < .15 and 1.527 < z < 1.554:
                    mix = min(1., max(0., (z - 1.539) / .004))
                    shade = rgb(skin) * .81 * mix + rgb(topcol) * .85 * (1-mix)
                    tint.data[vertex.index].color = (*shade, 1)
                band = 1.542 - z
                if not (0.0 < band < 0.024 and abs(x) < 0.175):
                    continue
                edge = exp(-((band - 0.018) / 0.0016) ** 2)
                ridge = exp(-((band - 0.009) / 0.008) ** 4)
                color = tint.data[vertex.index]
                color.color = (*np.array(color.color[:3]) * (1 - 0.31 * ridge - 0.2 * edge), 1)
                vertex.co += vertex.normal * (0.0028 * ridge)
            m.update()
    if name in ("Henley", "Denim"):
        portrait.occlusion(m)
    o.parent = rig
    o.modifiers.new("Skin", "ARMATURE").object = rig
    return o


vs = []
fs = []
cs = []
ws = []


def add(p, c, w):
    vs.append(tuple(p))
    cs.append(c)
    ws.append(w)
    return len(vs) - 1


def flush(n):
    mesh(n, vs, fs, cs, ws)
    vs.clear()
    fs.clear()
    cs.clear()
    ws.clear()


def strip(a, b):
    for j in range(len(a)):
        fs.append((a[j - 1], a[j], b[j], b[j - 1]))


def tube(points, r, c, w="head", n=6):
    d = (Vec(points[-1]) - Vec(points[0])).normalized()
    u = d.orthogonal().normalized()
    v = d.cross(u)
    for i, p in enumerate(points):
        rr = float(r[i] if isinstance(r, list) else r)
        row = [
            add(Vec(p) + rr * (cos(a) * u + sin(a) * v), c, w)
            for a in np.arange(n) * tau / n
        ]
        if i:
            strip(last, row)
        else:
            fs.append(row[::-1])
        last = row
    fs.append(row)


def oval(p, r, c, w="head", n=12, k=8):
    p = np.asarray(p, dtype=float)
    for i, t in enumerate(np.linspace(-1.57, 1.57, k + 1)):
        row = [
            add(p + np.array(r) * [cos(t) * cos(a), cos(t) * sin(a), sin(t)], c, w)
            for a in np.arange(n) * tau / n
        ]
        if i:
            strip(last, row)
        last = row


# sculpted skin and fitted vest
fbody = np.array(F["body"])
N = np.zeros_like(V)
for f in fbody:
    a, b, c, d = V[f]
    N[f] += np.cross(c - a, d - b)
N /= np.maximum(np.linalg.norm(N, axis=1)[:, None], 1e-9)


def face(x, y, z):
    x = abs(x)
    hair = z > 1.743 + profile.get("hairline", 0) - 0.087 * min(
        1, max(0, (y + 0.122) / 0.15)
    ) + 0.004 * sin(65 * x) and (x < 0.079 or z > 1.71)
    beard = (
        y < -0.066
        and z > 1.573 + 0.012 * min(1, x / 0.072)
        and z < 1.609 + 0.064 * (x / 0.075) ** 1.7
        and x < 0.077
        and (x > 0.023 or z < 1.604)
        and y < -0.094 + x * 0.51
    )
    moust = y < -0.151 and 1.622 - 4 * x * x < z < 1.632 - 9 * x * x and x < 0.034
    return (
        hair and style != "bald" and (style != "fine" or z > 1.774),
        (beard or moust) and bearded,
    )


tailored = outfit == "tee" and profile.get("tailored_sleeve", False)


def tank(x, y, z):
    x = abs(x)
    if tailored:
        # Cut the cuff across the upper arm in its bind pose.
        sleeve = (.276 - x) * .66 + (z - 1.35) * .75
        return min(1.542 - z, max(.196 - x, sleeve))
    if outfit != "tank":
        return min(1.542 - z, (0.49 if outfit in ("long", "dress") else 0.312) - x)
    return min(
        0.154 + 0.054 * min(1, max(0, (1.46 - z) / 0.15)) - x + max(0, 1.34 - z),
        (1.428 + 0.037 * tanh((y + 0.04) * 22)) + 0.148 * (x / 0.105) ** 2 - z,
        1.56 - z,
    )


def trim(f):
    vals = [tank(*V[i]) for i in f]
    for side in [1, -1]:
        row = []
        edge = []
        for k, i in enumerate(f):
            j = f[k - 1]
            a, b = vals[k - 1], vals[k]
            if (a > 0) != (b > 0):
                t = a / (a - b)
                p = V[j] * (1 - t) + V[i] * t
                n = N[j] * (1 - t) + N[i] * t
                ww = {
                    u: W[i].get(u, 0) * t + W[j].get(u, 0) * (1 - t)
                    for u in set(W[i]) | set(W[j])
                }
                edge.append((p, n, ww))
                row.append(
                    add(
                        p + (0.007 if side > 0 else 0) * n,
                        rgb(topcol) * 0.74 if side > 0 else skin,
                        ww,
                    )
                )
            if b * side >= 0:
                row.append(
                    add(
                        V[i] + ((0.009 if outfit == "tank" else 0.003) if side > 0 else 0) * N[i],
                        topcol if side > 0 else skin,
                        W[i],
                    )
                )
        if len(row) > 2:
            fs.append(row)
        if side > 0 and len(edge) == 2:
            rim = [
                add(p + d * n, rgb(topcol) * 0.56, ww)
                for d in [0, 0.007]
                for p, n, ww in edge
            ]
            fs.append([rim[i] for i in [0, 1, 3, 2]])
            welt = []
            for p, n, ww in edge:
                welt.append(
                    [
                        add(p + n * d, rgb(topcol) * tint, ww)
                        for d, tint in [(0.007, 0.54), (0.008, 1.24)]
                    ]
                )
            fs.append(welt[0] + welt[1][::-1])


cache = {}
for f in fbody:
    x, y, z = V[f].mean(0)
    if z < 0.103 or (hem + 0.045 < z < 1.008 and abs(x) < 0.24):
        continue
    if (1.228 if tailored else 1.285) < z < 1.58 and (abs(x) < 0.245 if outfit == "tank" else True):
        vals = [tank(*V[i]) for i in f]
        if min(vals) < 0 < max(vals):
            trim(f)
            continue
    shirt = (
        1.008 <= z < 1.557
        and abs(x)
        < (
            0.221
            if outfit == "tank"
            else (0.49 if tailored or outfit in ("long", "dress") else 0.312)
        )
        and tank(x, y, z) > 0
    )
    row = []
    for i in f:
        key = (i, shirt)
        if key not in cache:
            p = V[i].copy()
            x, y, z = p
            h, b = face(*p)
            c = rgb(skin) * (0.978 + random.random() * 0.039)
            if shirt:
                p += N[i] * (0.009 if outfit == "tank" else 0.003)
                c = rgb(topcol) * (0.91 + 0.035 * sin(x * 125 + z * 14))
                # patterns follow the mesh
                if pattern == "check":
                    c *= 0.34 if int(z * 35) % 2 or int(abs(x) * 32) % 2 else 1.3
                if (
                    pattern == "print"
                    and sin(142 * x + 14 * z) * cos(152 * z + 33 * x) > 0.54
                ):
                    c = rgb("f5dbbf")
                if female and 1.27 < z < 1.43 and abs(x) < 0.16 and y < -0.08:
                    p[1] = min(p[1], -0.134 + 0.058 * (x / 0.16) ** 2)
                if pattern == "vest" and abs(x) > 0.206:
                    c = rgb("686558")
            elif z > 1.53:
                warmth = exp(
                    -(((abs(x) - 0.043) / 0.026) ** 2) - ((z - 1.66) / 0.019) ** 2
                )
                c *= np.array([1 + 0.08 * warmth, 1 - 0.22 * warmth, 1 - 0.15 * warmth])
                # Broad occlusion stays in rest space through facial expressions.
                if y < -0.095:
                    orbit = exp(-((abs(x) - 0.031) / 0.021) ** 2 - ((z - 1.691) / 0.011) ** 2)
                    crease = exp(-((abs(x) - 0.011) / 0.006) ** 2 - ((z - 1.646) / 0.004) ** 2)
                    c *= 1 - 0.21 * orbit - 0.44 * crease
                c *= 1 - 0.38 * exp(-((z - 1.565) / 0.027) ** 2)
                if h or b:
                    p += N[i] * (
                        (
                            0.006
                            if h
                            else (
                                0.001
                                if beard == "stubble"
                                else 0.002 if z > 1.614 else 0.008
                            )
                        )
                        + random.random() * 0.0016
                    )
                    c = rgb(haircol) * (0.65 + random.random() * 0.46)
                    if b and not h and beard == "stubble":
                        density = min(0.86, 0.62 + abs(x) * 3 + max(0, 1.6 - z) * 8)
                        c = c * density + rgb(skin) * (1 - density)
                elif abs(x) < 0.033 and 1.6 < z < 1.63 and y < -0.15:
                    # Fade into the cheek and taper both lips at the corners.
                    distance = z - (1.616 + 2.6 * x * x)
                    shape = (x / 0.025) ** 2 + (distance / 0.0065) ** 2
                    tint = min(1, max(0, 1.65 - shape))
                    lip = rgb(skin) * np.array([0.87, 0.48, 0.57])
                    c = c * (1 - tint) + lip * tint * (1 - 0.54 * exp(-(distance / 0.0016) ** 2))
                elif abs(x) < 0.053 and 1.675 < z < 1.704 and y < -0.132:
                    c *= 0.72
            cache[key] = add(p, c, W[i] or "head")
        row.append(cache[key])
    fs.append(row)
flush("Henley")


def button_band(garment):
    """Fit a folded front placket to the finished rest mesh and its weights."""
    from mathutils.bvhtree import BVHTree
    from mathutils.geometry import barycentric_transform

    surface = garment.data
    surface.calc_loop_triangles()
    triangles = [tuple(t.vertices) for t in surface.loop_triangles]
    points = [v.co.copy() for v in surface.vertices]
    tree = BVHTree.FromPolygons(points, triangles, all_triangles=True)

    def fit(x, z):
        hit, _, index, _ = tree.ray_cast(Vec((x, -0.55, z)), Vec((0, 1, 0)))
        if hit is None:
            return None
        ids = triangles[index]
        weights = barycentric_transform(
            hit, *(points[i] for i in ids), Vec((1, 0, 0)), Vec((0, 1, 0)), Vec((0, 0, 1))
        )
        recipe = collections.defaultdict(float)
        for i, amount in zip(ids, weights):
            for entry in surface.vertices[i].groups:
                recipe[garment.vertex_groups[entry.group].name] += max(0, amount) * entry.weight
        return hit, dict(recipe) or "spine02"

    # Hit each vertex separately so the seam tracks the collar and sternum.
    cross_section = [(-.018, .001, .48), (-.016, .003, 1.48), (-.014, .003, .65),
                     (-.002, .004, .88), (0., .005, .46), (.013, .004, .82),
                     (.015, .004, 1.48), (.017, .001, .52)]
    last = []
    for z in np.linspace(1.538, 1.393, 35):
        row = []
        for x, depth, dye in cross_section:
            sample = fit(x, z)
            if sample is None:
                return
            p, groups = sample
            row.append(add(p + Vec((0, -depth, 0)), rgb(topcol) * dye, groups))
        for j in range(len(last) - 1):
            fs.append([last[j], row[j], row[j+1], last[j+1]])
        last = row
    for z in (1.505, 1.461, 1.417):
        sample = fit(0, z)
        if sample is None:
            return
        p, groups = sample
        oval(p + Vec((0, -.006, 0)), [.0078, .0024, .0078], "49352b", groups, 16, 5)
        oval(p + Vec((0, -.007, 0)), [.0062, .002, .0062], "aa8661", groups, 12, 5)
        for sign in (-1, 1):
            oval(p + Vec((sign*.0017, -.009, 0)), [.001, .0005, .001], "332421", groups, 6, 4)


default_band = "buttons" if outfit == "tee" and pattern == "plain" and years >= 18 else "none"
if outfit != "tank" and profile.get("fastening", default_band) == "buttons":
    button_band(sc.objects["Henley"])
    if fs:
        flush("Fastening")
    else:
        vs.clear()
        cs.clear()
        ws.clear()
# Keep the shorts hem and piping skinned to the same vertices.
boundary = collections.Counter()

# shorts from fitted garment topology
cache = {}
for f in F["helper-tights"]:
    x, y, z = V[f].mean(0)
    if not hem < z < 1.08 or abs(x) > 0.26:
        continue
    boundary.update(tuple(sorted((i, f[k - 1]))) for k, i in enumerate(f))
    row = []
    for i in f:
        if i not in cache:
            p = V[i].copy()
            x, y, z = p
            if z < 0.87:
                p[0] += (x - copysign(0.126 if z > 0.55 else 0.18, x)) * (
                    0.33 if hem < 0.2 else 0.17
                )
                p[1] += (y + 0.035) * (0.22 + 0.36 * max(0, 1 - abs(z - 0.57) / 0.23))
            else:
                p[:2] *= 1.105
            if z < hem + 0.048:
                p[2] = hem + 0.007 + (z - hem) * 0.23
            if hem < 0.2 and z < 0.42:
                p[0] += copysign(0.013 * sin((z - 0.13) * 9), x)
            c = (
                rgb(jean) * (0.94 + 0.06 * sin(115 * x + 55 * z))
                if z > hem + 0.022
                else rgb(jean) * 0.66
            )
            cache[i] = add(p, c, W[i] or "root")
        row.append(cache[i])
    fs.append(row)
for (i, j), count in boundary.items():
    if count != 1:
        continue
    rows = []
    for idx in (i, j):
        x, y, z = vs[cache[idx]]
        vertical = 1 if z < 0.9 else -1
        normal = Vec(
            (x - (copysign(0.128, x) if z < 0.9 else 0), y + 0.02, 0)
        ).normalized()
        rows.append(
            [
                add(
                    Vec((x, y, z + vertical * dz)) + normal * thick,
                    rgb(jean) * k,
                    W[idx] or "root",
                )
                for dz, thick, k in [
                    (0, 0, 0.75),
                    (0.002, 0.004, 0.85),
                    (0.012, 0.005, 1.1),
                    (0.014, 0.0055, 1.66),
                    (0.016, 0.003, 0.6),
                    (0.018, 0, 1),
                ]
            ]
        )
    for k in range(len(rows[0]) - 1):
        fs.append(rows[0][k : k + 2] + rows[1][k : k + 2][::-1])
flush("Denim")
portrait.brows(sc.objects["Henley"].data, head, profile.get("face_width", 1),
               profile.get("eye_spacing", 0), haircol, rgb, tube, female)
for s in (1, -1):
    portrait.eye(s, add, strip, rgb, iris)
    oval([s*.030-.0014, -.1514, 1.6893], [.00058, .0003, .00058], "f5e6d3", n=8, k=5)
    # A thin upper eyelid sweeps over the cornea during a blink.
    for k, x in enumerate(np.linspace(-0.013, 0.013, 17)):
        curve = sqrt(max(0, 1 - (x / 0.013) ** 2))
        y = -0.15125 + 0.004 * (x / 0.013) ** 2 + s*x*.18
        z = 1.6878 + 0.00385 * curve + s*x*.055
        row = [
            add((s * 0.03 + x, y + dy, z + dz), c, w)
            for dy, dz, c, w in [
                (0, 0, "59322a", "Blink"),
                (0, 0.00075, rgb(skin) * 0.67, "Blink"),
                (0.0003, 0.004, skin, {"Blink": 0.65, "head": 0.35}),
                (0.003, 0.009, skin, "head"),
            ]
        ]
        if k:
            for h in range(3):
                fs.append(last[h : h + 2] + row[h : h + 2][::-1])
        last = row
    # Curved lash line and lower lid taper into both canthi.
    for upper in (False, True):
        points, widths = [], []
        for q in np.linspace(-1, 1, 17):
            arch = sqrt(max(0, 1 - q * q))
            points.append((s * (0.03 + 0.013 * q), -0.1515 + 0.004 * q * q + q*.00234,
                           1.6878 + (0.00385 if upper else -0.0036) * arch + q*.00071))
            widths.append(0.00014 + arch * (0.00052 if upper else 0.00061))
        tube(points, widths, rgb(haircol if upper else skin) * 0.68,
             "Blink" if upper else "head", n=5)
# Protect eyelids, lashes and pupils from the garment and hair decimator.
flush("EyeDetail")
for s, t in [(1, ".L"), (-1, ".R")]:
    # sneakers
    w = "foot" + t
    for i, (z, rx, ry, y, c) in enumerate(
        [
            (0.001, 0.06, 0.144, -0.065, "312e2d"),
            (0.012, 0.066, 0.153, -0.065, "4a403a"),
            (0.015, 0.067, 0.154, -0.065, "d8c7ad"),
            (0.036, 0.068, 0.154, -0.065, "ede0cb"),
            (0.04, 0.065, 0.15, -0.065, "423e3e"),
            (0.063, 0.065, 0.147, -0.064, "514d49"),
            (0.079, 0.059, 0.135, -0.058, "655c51"),
            (0.103, 0.054, 0.089, -0.02, "373535"),
            (0.128, 0.053, 0.066, -0.005, "4b4642"),
            (0.133, 0.046, 0.06, -0.005, "c2b6a5"),
            (0.124, 0.039, 0.048, -0.005, "272125"),
        ]
    ):
        if 0.039 < z < 0.132:
            c = profile.get("shoes", "574941")
        row = [
            add(
                [
                    s * 0.199 + rx * copysign(abs(cos(a)) ** 0.78, cos(a)),
                    y + ry * sin(a),
                    z,
                ],
                c,
                w,
            )
            for a in np.arange(24) * tau / 24
        ]
        if i:
            strip(last, row)
        else:
            fs.append(row[::-1])
        last = row
    for j in range(5):
        y = -0.144 + j * 0.014
        z = 0.087 + j * 0.009
        tube(
            [
                (0.199 * s - 0.031, y, z - 0.008),
                (0.199 * s, y, z),
                (0.199 * s + 0.031, y, z - 0.008),
            ],
            0.003,
            "d2c8b8",
            w,
        )
    for j in range(3):
        tube(
            [
                (0.199 * s + 0.064 * s, -0.084 + j * 0.023, 0.049),
                (0.199 * s + 0.054 * s, -0.055 + j * 0.023, 0.095),
            ],
            0.005,
            "b3a18f",
            w,
        )
# Surface rooted, opaque tapered hair ribbons. Tangent comb direction follows
# the scalp on both sides. No transparency sorting or per-strand draw calls.
for face_indices in fbody:
    center = V[face_indices].mean(0)
    if center[2] < 1.53:
        continue
    h, b = face(*center)
    if not (h or b):
        continue
    if style == "coils" and h:
        oval(
            center + N[face_indices].mean(0) * 0.011,
            [0.013, 0.013, 0.014],
            haircol,
            n=7,
            k=5,
        )
        continue
    area = (
        np.linalg.norm(
            np.cross(
                V[face_indices[2]] - V[face_indices[0]],
                V[face_indices[3]] - V[face_indices[1]],
            )
        )
        * 0.5
    )
    for _ in range(min(38, 1 + int(area * (31000 if h else 126000)))):
        u, v = random.random(), random.random()
        bary = np.array([(1 - u) * (1 - v), u * (1 - v), u * v, (1 - u) * v])
        p = Vec(bary @ V[face_indices])
        normal = Vec(bary @ N[face_indices]).normalized()
        hair, beard_here = face(*p)
        if not (hair or beard_here):
            continue
        short = p.z > 1.614
        length = (
            (0.035 if p.z > 1.754 else 0.015)
            if hair
            else (0.004 if beard == "stubble" else 0.007 if short else 0.015)
        )
        length *= random.uniform(0.76, 1.18)
        comb = (
            Vec((-0.6, 1, -0.22 if p.z > 1.75 else -1))
            if hair
            else Vec((copysign(0.65, p.x) if short else -0.15 * p.x, 0, -1))
        )
        comb.x += random.uniform(-0.22, 0.22)
        along = (comb - normal * comb.dot(normal)).normalized()
        across = normal.cross(along).normalized()
        base = (
            0.005
            if hair
            else 0.001 if beard == "stubble" else 0.002 if short else 0.006
        )
        width = random.uniform(0.00054, 0.00165) if hair else 0.00038
        tint = rgb(haircol) * random.uniform(0.42, 1.52)
        if not hair and beard == "stubble":
            tint = .75 * tint + .25 * rgb(skin)
        for t, r in [(0, 0.72), (0.38, 1), (0.78, 0.54), (1, 0.035)]:
            mid = (
                p
                + along * length * t
                + normal * (base + length * (0.17 * sin(pi * t) - 0.14 * t * t))
            )
            row = [
                add(
                    mid + across * width * r * sign,
                    tint * (0.76 + 0.27 * sin(t * pi)),
                    "head",
                )
                for sign in [-1, 1]
            ]
            if t:
                fs.append(last + row[::-1])
            last = row


def rot(axis, d):
    return Q(Vec(axis), radians(d))


def X(d):
    return rot((1, 0, 0), d)


def Y(d):
    return rot((0, 1, 0), d)


def Z(d):
    return rot((0, 0, 1), d)


def aim(b, vec):
    e = arm.bones[b]
    return (e.tail_local - e.head_local).rotation_difference(Vec(vec))


def pose(name, t):
    ph = t * tau
    u = sin(ph)
    v = cos(ph)
    walk = name == "Walk"
    run = name == "Run"
    sit = name == "Sit"
    wave = name == "Gesture"
    carry = name == "Carry"
    grill = name == "Grill"
    g = (1 - v) * 0.5
    moving = walk or run
    if infant or chair:
        sit = True
        walk = False
        run = False
    if name in ("Reach", "Eat", "Drink", "Talk"):
        wave = False
    A = {
        "root": Q(),
        "spine02": X(1.6 * u + grill * 7),
        "spine01": Z((walk * 6 + run * 11) * u + grill * 9 * g),
        "head": Z(4 * u + wave * 9 * v)
        @ X(grill * (18 + g * 8) + wave * 4 * sin(2 * ph)),
    }
    if name == "Talk":
        # A nod and return to the listener between phrases.
        A["head"] = Z(3*u) @ X(5*g*sin(2*ph-.4))
    if name == "Idle" and not infant:
        A["spine01"] = Z(2.1*u) @ X(-1.3*sin(ph-.52))
        A["head"] = Z(3*u + 1.5*sin(2*ph)) @ X(1.7 + 1.1*v)
    sway = 0.019 * bulk + 0.006
    lift = (0.07 * v * v - 0.116) if run else (-0.016 - 0.054 * u * u)
    rig.pose.bones["root"].location = arm.bones[
        "root"
    ].matrix_local.to_quaternion().inverted() @ Vec(
        (
            -sway * v if walk or run else 0.009 * u,
            0,
            (-0.84 if infant and not moving else -0.45 * sit)
            + (0 if chair or infant else bounce(name, g, u))
            + (lift if walk or run else 0.002 * u),
        )
    )
    for s, h in [(1, ".L"), (-1, ".R")]:
        swing = -s * u if walk or run else s * u * (0.77 if years < 12 else 1)
        thigh = (walk * 26 + run * 49) * swing + sit * 91 + run * 16 + walk * 5
        knee = -(
            walk * (9 + 31 * max(0, s * v)) + run * (35 + 64 * max(0, s * v)) + sit * 91
        )
        A["upperleg01" + h] = X(-thigh) @ Y(s * 3)
        A["lowerleg01" + h] = X(-thigh - knee) @ Y(s * 3)
        A["foot" + h] = X(max(0, -thigh) * 0.7)
        if walk or run:
            # Pin contact boundaries to whole keys at 24 fps (3 of 20, 6 of 24 or 7 of 28).
            stance = 0.30 if run else 0.50
            phase = (t + stance / 2 + (0.5 if s > 0 else 0)) % 1
            stride = (0.375 if run else 0.303) * (
                1 - 0.12 * (years < 12) - 0.045 * bulk
            )
            profile["run_cycle" if run else "walk_cycle"] = (
                2 * stride / stance * rig_scale
            )
            swing_phase = max(0, (phase - stance) / (1 - stance))
            travel = (
                2 * phase / stance - 1 if phase <= stance else cos(pi * swing_phase)
            )
            rise = sin(pi * swing_phase) ** 2
            hip, knee, ankle = [
                Vec(joint(b + h)) for b in ("upperleg01", "lowerleg01", "foot")
            ]
            delta = Vec((-sway * v, 0, lift))
            target = (
                ankle
                + Vec((0, travel * stride, rise * (0.256 if run else 0.089)))
                - delta
            )
            axis = (target - hip).normalized()
            a_len, b_len = (knee - hip).length, (ankle - knee).length
            d = min((target - hip).length, a_len + b_len - 0.00001)
            projection = (a_len * a_len - b_len * b_len + d * d) / (2 * d)
            pole = Vec((s * 0.09, -1, 0))
            bend = (pole - axis * pole.dot(axis)).normalized()
            mid = axis * projection + bend * sqrt(max(0, a_len * a_len - projection**2))
            A["upperleg01" + h] = (knee - hip).rotation_difference(mid)
            A["lowerleg01" + h] = (ankle - knee).rotation_difference(axis * d - mid)
            A["foot" + h] = X(rise * (36 if run else 15) * (1 + travel))
        a = -(walk * 23 + run * 48) * swing - 5
        b = a + (run * 76 + walk * 16 + 15)
        spread = 0.405
        if sit:
            a, b = 22, 66
        if wave and s == 1:
            a, b, spread = 48, 151 + u * 9, 0.92
        if carry:
            a, b, spread = 17, 87 + u * 2, 0.24
        if grill and s == -1:
            a, b, spread = 12 + 26 * g, 104 - 39 * g, 0.21
        if chair and moving:
            a, b, spread = -14 + 29 * u, 39 + 23 * v, 0.32
        if infant and not moving:
            A["upperleg01" + h] = Z(s * 30) @ X(-98)
            A["lowerleg01" + h] = Z(s * 18) @ X(-80)
            A["foot" + h] = Z(s * 18) @ X(-72)
            a, b = 32, 73
        if infant and moving:
            A["spine05"] = X(68)
            A["spine02"] = X(68)
            A["spine01"] = X(68)
            A["head"] = X(18)
            A["upperleg01" + h] = X(-26 * swing)
            A["lowerleg01" + h] = X(87)
            A["foot" + h] = X(82)
            a, b, spread = 14 * swing, 6, 0.19
        if name == "Talk":
            a, b, spread = 8 + 6 * swing, 69 + swing * 21, 0.45
        if name in ("Reach", "OpenDoor") and s == -1:
            a, b, spread = 12 + 42 * g, 42 + 53 * g, 0.09
        if name in ("Pickup", "PutDown"):
            a, b, spread = 15 + 18 * g, 38 + 54 * g, 0.19
        if name == "Dance":
            a, b, spread = 42 + 28 * swing, 108 + 35 * swing, 0.7
        if name == "Football":
            a, b, spread = -12 * swing, 32, 0.74
        if name == "Craft":
            a, b, spread = 22 + g * 23, 86 + 48 * s * g, 0.18
        if name == "Garden":
            a, b, spread = 28 + s * 16 * u, 63 + s * 20 * u, 0.32
        if name == "Jump":
            a, b, spread = 75 * g, 119 * g, 0.54
        if name in ("Eat", "Drink") and s == -1:
            a, b, spread = 28 + g * 30, 90 + g * 70, 0.16
        top = "upperarm01" + h
        fore = "lowerarm01" + h
        hand = "wrist" + h
        A[top] = aim(top, X(-a) @ Vec((s * spread, 0, -1)))
        A[fore] = aim(
            fore,
            X(-b)
            @ Vec(
                (
                    s
                    * (
                        0.48 * u
                        if wave and s == 1
                        else (
                            -0.53 * g
                            if name in ("Eat", "Drink") and s == -1
                            else 0.16 if chair else -0.21 if carry or sit else -0.042
                        )
                    ),
                    0,
                    -1,
                )
            ),
        )
        A[hand] = A[fore]
        if grill and s == -1:
            A[hand] = rot((0, -1, 0), sin(ph) * 53) @ A[fore]
        for j in range(1, 6):
            for k in range(1, 4):
                idx = "finger%d-%d" % (j, k) + h
                curl = (
                    0
                    if wave and s == 1
                    else (48 if grill and s == -1 else 23 if carry else 9)
                )
                A[idx] = A[hand] @ rot(
                    (0, -0.67, 0.74), -s * k * curl * (1 if j > 1 else -0.31)
                )
    accent(name, ph, A, X, Y, Z, chair, infant)
    if chair and moving:
        for b in ("WheelL", "WheelR"):
            # One turn per clip. Keep quaternion signs continuous across pi.
            # The axis-angle constructor wraps and reverses intermediate poses.
            A[b] = Q((cos(ph / 2), sin(ph / 2), 0, 0))
    for p in rig.pose.bones:
        b = p.name
        q = arm.bones[b].matrix_local.to_quaternion()
        if b not in A:
            A[b] = A.get(parents.get(b), Q())
        p.rotation_quaternion = (
            q.inverted() @ A.get(parents.get(b), Q()).inverted() @ A[b] @ q
        )
    return A


def crate(x, y, z, r, d, h, c, b):
    a = []
    for t in [z - h, z + h]:
        a.append(
            [
                add((x + i * r, y + j * d, t), c, b)
                for i, j in [(-1, -1), (1, -1), (1, 1), (-1, 1)]
            ]
        )
    strip(*a)
    fs.extend([a[0][::-1], a[1]])


def hoop(center, radius, width, color, group="head", axis=1, n=24):
    for j in range(n + 1):
        a = tau * j / n
        row = []
        for k in range(6):
            t = tau * k / 6
            r = radius + width * cos(t)
            p = [r * cos(a), r * sin(a), width * sin(t)]
            if axis == 0:
                p = [p[2], p[0], p[1]]
            if axis == 1:
                p = [p[1], p[2], p[0]]
            row.append(add(np.array(center) + p, color, group))
        if j:
            strip(row, last)
        last = row


if style in ("long", "bun", "curls"):
    length = float(profile.get("length", 0.31))
    for j, a in enumerate(np.linspace(-0.43, pi + 0.43, 39 if style != "bun" else 0)):
        pts = []
        k = random.uniform(0.75, 1.05)
        for t in np.linspace(0, 1, 11):
            r = (
                0.062
                + 0.044 * sin(min(1, t * 3) * 1.57)
                + (
                    0.009 * sin(j * 3 + t * 21)
                    if style == "curls"
                    else 0.004 * sin(j + t * 8)
                )
            )
            pts.append(
                (
                    r * cos(a) * (1 + 0.21 * t),
                    -0.05 + r * sin(a) + 0.032 * t,
                    1.77 - length * k * t,
                )
            )
        tube(
            pts,
            [
                0.011,
                0.015,
                0.016,
                0.015,
                0.014,
                0.014,
                0.015,
                0.013,
                0.013,
                0.008,
                0.001,
            ],
            rgb(haircol) * random.uniform(0.56, 1.3),
            n=5,
        )
    if style == "bun":
        oval([0.014, 0.014, 1.805], [0.051, 0.057, 0.043], haircol)
        # Twist the gathered locks from the nape over the crown.
        for a in np.arange(52) * tau / 52:
            points = []
            for t in np.linspace(0, 1, 15):
                angle = a + t * 1.75
                r = sin(.4 + t * 2.67) * (1 + .055*sin(7*a + t*3))
                points.append((.014+.052*r*cos(angle), .014+.058*r*sin(angle),
                               1.805-.044*cos(.4 + t*2.67)))
            tube(points, [.001+.004*sin(pi*t) for t in np.linspace(0,1,15)],
                 rgb(haircol)*random.uniform(.68,1.75), n=5)
if accessory == "glasses":
    for s in [-1, 1]:
        hoop((s * 0.033, -0.171, 1.688), 0.028, 0.0026, "221d21")
        tube(
            [
                (s * 0.061, -0.172, 1.693),
                (s * 0.087, -0.082, 1.694),
                (s * 0.088, -0.028, 1.68),
            ],
            0.0025,
            "231a16",
        )
    tube(
        [(-0.007, -0.171, 1.694), (0, -0.174, 1.697), (0.007, -0.171, 1.694)],
        0.002,
        "332828",
    )
if accessory in ("beanie", "cap", "helmet"):
    cap = {"beanie": "e1c9ae", "cap": "252329", "helmet": "416086"}[accessory]
    for i, t in enumerate(np.linspace(0, pi / 2, 10)):
        row = [
            add(
                [
                    0.103 * cos(a) * cos(t),
                    -0.049 + 0.132 * sin(a) * cos(t),
                    1.722 + 0.109 * sin(t),
                ],
                rgb(cap) * (1 if i else 0.76),
                "head",
            )
            for a in np.arange(32) * tau / 32
        ]
        if i:
            strip(last, row)
        last = row
    if accessory == "cap":
        oval([0, 0.073, 1.719], [0.093, 0.087, 0.01], cap)
    if accessory == "beanie":
        oval([0, -0.045, 1.844], [0.035] * 3, "ebd8bc")
    if accessory == "helmet":
        for s in [-1, 1]:
            tube(
                [
                    (s * 0.094, -0.081, 1.733),
                    (s * 0.07, -0.095, 1.60),
                    (0, -0.116, 1.558),
                ],
                0.005,
                "242329",
            )
if outfit == "dress":
    for i in range(13):
        row = []
        t = i / 12
        for a in np.arange(40) * tau / 40:
            r = 0.161 + 0.111 * t + 0.012 * t * sin(14 * a)
            row.append(
                add(
                    [r * cos(a), -0.034 + r * 0.82 * sin(a), 1.204 - 0.545 * t],
                    rgb(topcol) * (0.73 if i in (1, 8, 12) else 1),
                    {"root": t, "spine03": 1 - t},
                )
            )
        if i:
            strip(row, last)
        last = row
if chair:
    for s, b in [(1, "WheelL"), (-1, "WheelR")]:
        hub = np.array([s * 0.296, 0.016, 0.325])
        hoop(hub, 0.301, 0.024, "24272d", b, 0, 40)
        hoop(hub, 0.274, 0.009, "adb2b8", b, 0, 36)
        hoop(hub + [s * 0.046, 0, 0], 0.266, 0.011, "acafb2", b, 0, 36)
        for a in np.arange(18) * tau / 18:
            tube(
                [hub, hub + [0, 0.28 * cos(a), 0.28 * sin(a)]], 0.0028, "939ba8", b, n=4
            )
        oval(hub, [0.041, 0.031, 0.031], "1d2631", b)
        x = s * 0.234
        tube(
            [(x, 0.18, 0.99), (x, 0.18, 0.34), (x, -0.38, 0.25), (x, -0.42, 0.1)],
            0.021,
            "195ca8",
            "Frame",
        )
        tube(
            [(x, 0.18, 0.46), (x, -0.35, 0.46), (x, -0.46, 0.17)],
            0.019,
            "266abf",
            "Frame",
        )
        tube([(x, 0.16, 0.73), (x, -0.266, 0.73)], 0.027, "23232a", "Frame")
        hoop([x, -0.403, 0.081], 0.064, 0.017, "202329", "Frame", 0, 18)
        tube([(x, -0.43, 0.034), (x, -0.664, 0.034)], 0.022, "252932", "Frame")
    crate(0, -0.074, 0.40, 0.238, 0.25, 0.044, "23232a", "Frame")
    crate(0, 0.153, 0.737, 0.233, 0.035, 0.255, "292931", "Frame")
    crate(0, -0.556, 0.027, 0.236, 0.116, 0.018, "262d38", "Frame")
    flush("Mobility")
if not chair:
    flush("Groom and trainers")
if grilling:
    for s in [-1, 1]:
        tube(
            [
                (s * 0.006, 0.095, 0),
                (s * 0.009, 0, 0),
                (s * 0.026, -0.19, 0),
                (s * 0.029, -0.249, 0),
            ],
            0.005,
            "c5c3bc",
            "Tongs",
        )
        oval([s * 0.029, -0.23, 0], [0.005, 0.033, 0.016], "c4c2bb", "Tongs")
        tube([(s * 0.009, 0.063, 0), (s * 0.01, -0.043, 0)], 0.009, "31282a", "Tongs")
        crate(0, 0.132 * s, 0, 0.18, 0.009, 0.094, "9f5b30", "Box")
        crate(0.171 * s, 0, 0, 0.009, 0.132, 0.094, "bc824e", "Box")
        for i in range(2):
            crate(0, 0.142 * s, 0.062 - i * 0.115, 0.18, 0.004, 0.011, "dfab6a", "Box")
    crate(0, 0, -0.086, 0.17, 0.13, 0.008, "905429", "Box")

    def wing(x, y, z, b):
        oval([x, y, z], [0.029, 0.048, 0.021], "aa4921", b)
        oval([x + 0.016, y + 0.044, z + 0.004], [0.016, 0.035, 0.014], "d78235", b)
        for i in range(3):
            tube(
                [
                    (x - 0.017, y - 0.018 + i * 0.016, z + 0.014),
                    (x, y - 0.018 + i * 0.016, z + 0.021),
                    (x + 0.017, y - 0.018 + i * 0.016, z + 0.014),
                ],
                0.0017,
                "572616",
                b,
            )

    wing(0, 0, 0, "Wing")
    bb = "Barbecue"
    for i, (z, r, c) in enumerate(
        [
            (0.64, 0.05, "28282c"),
            (0.67, 0.17, "302e30"),
            (0.75, 0.25, "45363a"),
            (0.84, 0.275, "292729"),
            (0.85, 0.277, "98918b"),
            (0.85, 0.264, "8a8581"),
            (0.804, 0.24, "281919"),
        ]
    ):
        row = [
            add((r * cos(a), r * sin(a), z), c, bb) for a in np.arange(36) * tau / 36
        ]
        if i:
            strip(last, row)
        last = row
    fs.append(last)
    for a in np.arange(3) * tau / 3:
        tube(
            [(0.25 * cos(a), 0.25 * sin(a), 0), (0.14 * cos(a), 0.14 * sin(a), 0.7)],
            0.016,
            "575359",
            bb,
        )
    for x in np.arange(-0.25, 0.26, 0.026):
        y = sqrt(0.27**2 - x * x)
        tube([(x, -y, 0.852), (x, y, 0.852)], 0.003, "a79989", bb)
    for x, y in [(0.12, 0.05), (0.038, -0.12), (-0.088, -0.06)]:
        wing(x, y, 0.877, bb)
    flush("Kitchen")
# One small, packed repeat map, with constant UVs on the face and hands
image = B.data.images.new("Cotton", width=128, height=128, alpha=False)
y, x = np.mgrid[:128, :128]
noise = np.random.default_rng(7).uniform(-0.035, 0.035, x.shape)
weave = (
    0.91 + 0.015 * np.cos(tau * (x + y) / 4) + 0.009 * np.cos(tau * y / 8) + noise
).clip(0, 1)
weave[:5, :5] = 1
image.pixels.foreach_set(
    np.stack([weave, weave, weave, np.ones_like(x)], axis=2).astype(np.float32).ravel()
)
image.pack()
tex = nt.nodes.new("ShaderNodeTexImage")
tex.image = image
mix = nt.nodes.new("ShaderNodeMixRGB")
mix.blend_type = "MULTIPLY"
mix.inputs[0].default_value = 1
nt.links.new(tex.outputs[0], mix.inputs[1])
nt.links.new(node.outputs[0], mix.inputs[2])
nt.links.new(mix.outputs[0], shader.inputs[0])
# Tangent-space twill map. Reserve a flat patch for untextured surfaces.
normal_image = B.data.images.new("Twill normals", width=128, height=128, alpha=False)
normal_image.colorspace_settings.name = "Non-Color"
dx = 0.058 * np.cos(tau * (x + y) / 4) + noise
dy = 0.064 * np.sin(tau * y / 8) + dx
normals = np.stack([dx, dy, np.ones_like(x)], axis=2)
normals /= np.linalg.norm(normals, axis=2, keepdims=True)
normals[:6, :6] = [0, 0, 1]
rgba = np.concatenate([0.5 + 0.5 * normals, np.ones((*x.shape, 1))], axis=2)
normal_image.pixels.foreach_set(rgba.astype(np.float32).ravel())
normal_image.pack()
texture = nt.nodes.new("ShaderNodeTexImage")
texture.image = normal_image
mapper = nt.nodes.new("ShaderNodeNormalMap")
nt.links.new(texture.outputs[0], mapper.inputs["Color"])
nt.links.new(mapper.outputs[0], shader.inputs["Normal"])
for obj in sc.objects:
    if obj.type != "MESH":
        continue
    m = obj.data
    uv = m.uv_layers.new(name="Weave")
    pos = np.array([tuple(v.co) for v in m.vertices])
    uvcoord = np.column_stack([(pos[:, 0] + 0.31 * pos[:, 1]) * 6.0, pos[:, 2] * 6.0])
    if obj.name == "Henley":
        cloth = np.array([1.008 < z < 1.56 and tank(x, y, z) > 0 for x, y, z in pos])
        uvcoord[~cloth] = 0.02
    if obj.name not in ("Denim", "Henley"):
        uvcoord[:] = 0.02
    indices = np.empty(len(m.loops), dtype=np.int32)
    m.loops.foreach_get("vertex_index", indices)
    # Put non-cloth polygons on integer-offset UV islands. The shader reads
    # the island per face, avoiding interpolation between cloth and skin.
    # Multiples of one preserve repeat sampling in other glTF viewers.
    uvloops = uvcoord[indices].copy()
    uvloops[:, 0] += 4.0  # Keep repeating material coordinates clear of ID islands.
    if obj.name != "Denim":
        centres = np.array([tuple(poly.center) for poly in m.polygons])
        px, py, pz = centres.T
        island = np.full(len(px), -12.)  # shoes, props, painted metal
        if obj.name == "Henley":
            island[:] = -4.  # skin
            island[np.array([1.008 < z < 1.56 and tank(x, y, z) > 0
                             for x, y, z in centres])] = 0.
        elif obj.name in ("Groom and trainers", "Mobility", "EyeDetail"):
            rest_z = 1.53 + (pz - 1.53) / head
            rest_y = (py + 0.05) / head - 0.05
            island[rest_z > 1.55] = -8.  # hair
            island[(abs(rest_z - 1.689) < 0.013) & (rest_y < -0.126)
                   & (abs(px) < 0.055 * head)] = -10.  # eyes
        counts = np.empty(len(m.polygons), dtype=np.int32)
        m.polygons.foreach_get("loop_total", counts)
        tags = np.repeat(island, counts)
        fixed = tags != 0
        uvloops[fixed] = 0.02
        uvloops[fixed, 0] += tags[fixed]
        skin_loops = tags == -4
        points = pos[indices[skin_loops]]
        uvloops[skin_loops, 0] += points[:, 0] * 0.36 + points[:, 1] * 0.12
        uvloops[skin_loops, 1] += points[:, 2] * 0.36
    uv.data.foreach_set("uv", uvloops.astype(np.float32).ravel())

rig.animation_data_create()
for name, n in actions(chair, infant, grilling, years):
    act = B.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    # Solve every foot contact directly. Interpolating the bent knee can bury the sole.
    step = 1 if name in ("Walk", "Run") and not (chair or infant) else 2
    for frame in range(0, n + 1, step):
        t = frame / n
        A = pose(name, t)
        B.context.view_layer.update()
        pb = rig.pose.bones
        wrist = pb["wrist.R"].head + A["wrist.R"] @ Vec((0.009, -0.104, -0.06))
        q = X(24 + 27 * (1 - cos(t * tau))) @ Y(90 * (1 - cos(t * tau)))
        tip = wrist + q @ Vec((0, -0.23, 0))
        offsets = expression(name, t, profile.get("smile", 0.65))
        blink = max(0, 1 - abs(frame - 2 * round(0.32 * n)) / 2.6) if n >= 48 else 0
        offsets["Blink"] = (0, -0.0006 * blink, -0.009 * blink)
        for key, offset in offsets.items():
            pb[key].location = arm.bones[
                key
            ].matrix_local.to_quaternion().inverted() @ Vec(offset)
            pb[key].keyframe_insert("location", frame=1 + frame)
        for b, loc, r in (
            []
            if not grilling
            else [
                ("Tongs", wrist, q),
                ("Wing", tip, q),
                ("Barbecue", (-0.23, -0.695, 0), Q()),
                ("Box", (0, -0.409, 1.035), Q()),
            ]
        ):
            on = name == ("Carry" if b == "Box" else "Grill")
            pb[b].scale = (1,) * 3 if on else (0.0001,) * 3
            pb[b].location = loc if on else (0, 0, 1)
            pb[b].rotation_quaternion = r if on else Q()
            for prop in ["location", "scale"]:
                pb[b].keyframe_insert(prop, frame=1 + frame)
        for p in pb:
            p.keyframe_insert("rotation_quaternion", frame=1 + frame)
        pb["root"].keyframe_insert("location", frame=1 + frame)
    if chair and name in ("Walk", "Run"):
        for curve in act.fcurves:
            if curve.data_path.startswith(('pose.bones["WheelL"]', 'pose.bones["WheelR"]')):
                for key in curve.keyframe_points:
                    key.interpolation = "LINEAR"
rig.animation_data.action = B.data.actions["Idle"]
sc.frame_end = 97
sc.frame_set(1)
rig.scale = (rig_scale,) * 3
B.ops.wm.save_as_mainfile(filepath=str(stage / (tag + ".blend")))


def export(suffix):
    B.ops.export_scene.gltf(
        filepath=str(stage / (tag + suffix + ".glb")),
        export_vertex_color="ACTIVE",
        export_animation_mode="ACTIONS",
        export_frame_range=False,
        export_frame_step=1,
        export_force_sampling=True,
        export_optimize_animation_size=True,
    )


export("")
portrait.remove_brow_fibers(sc.objects["EyeDetail"])
# Apply the modifier on temporary mesh copies. Both budgets start with the
# same bind mesh and weights, and the middle level retains all action tracks.
originals = {}
for o in list(sc.objects):
    if o.type != "MESH" or o.name in ("EyeDetail", "Kitchen", "Fastening"):
        continue
    originals[o] = o.data
    o.data = o.data.copy()
    B.context.view_layer.objects.active = o
    md = o.modifiers.new("Mid", "DECIMATE")
    md.ratio = 0.44 if o.name in ("Henley", "Mobility") else 0.25
    B.ops.object.modifier_move_to_index(modifier=md.name, index=0)
    B.ops.object.modifier_apply(modifier=md.name)
export("_mid")
for o, source in originals.items():
    temporary = o.data
    o.data = source
    B.data.meshes.remove(temporary)
for o in list(sc.objects):
    if o.type != "MESH":
        continue
    if o.name == "EyeDetail":
        continue
    if o.name == "Kitchen":
        B.data.objects.remove(o, do_unlink=True)
        continue
    B.context.view_layer.objects.active = o
    md = o.modifiers.new("Budget", "DECIMATE")
    md.ratio = (
        0.29
        if o.name == "Mobility"
        else 0.069 if o.name in ("Henley", "Denim") else 0.115
    )
    B.ops.object.modifier_move_to_index(modifier=md.name, index=0)
    B.ops.object.modifier_apply(modifier=md.name)
    o.data.validate()
    o.data.update()
for a in list(B.data.actions):
    if a.name not in (
        "Idle",
        "Walk",
        "Run",
        "Talk",
        "Gesture",
        "Dance",
        "Craft",
        "Garden",
        "Football",
        "Smile",
        "Jump",
        "Sit",
    ):
        B.data.actions.remove(a)
export("_lod")
(stage / (tag + ".json")).write_text(
    json.dumps(profile, ensure_ascii=False, indent=2), encoding="utf8"
)
for folder, suffix in [
    ("source", ".blend"),
    ("runtime", ".glb"),
    ("runtime", "_mid.glb"),
    ("runtime", "_lod.glb"),
    ("runtime", ".json"),
]:
    (root / folder).mkdir(exist_ok=True)
    (stage / (tag + suffix)).replace(root / folder / (tag + suffix))
