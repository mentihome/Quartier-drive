"""Rest-space portrait geometry and short-range occlusion for skinned meshes."""

import math
import random

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def surface(mesh):
    return BVHTree.FromPolygons(
        [v.co for v in mesh.vertices], [p.vertices for p in mesh.polygons]
    )


def occlusion(mesh):
    """Bake only nearby cavities. Keep the sun direction in the game."""
    tree = surface(mesh)
    tint = mesh.color_attributes["Tint"].data
    directions = []
    for k in range(14):
        z = math.sqrt((k + 0.5) / 14)
        radius = math.sqrt(1 - z * z)
        phase = k * 2.39996323
        directions.append(Vector((radius * math.cos(phase), radius * math.sin(phase), z)))
    up = Vector((0, 0, 1))
    for v in mesh.vertices:
        normal = v.normal
        if normal.length_squared < 0.9:
            continue
        origin = v.co + normal * 0.00055
        facial = origin.z > 1.53
        reach = 0.034 if facial else 0.087
        basis = up.rotation_difference(normal)
        rays = directions if facial else directions[::2]
        shade = 0
        for direction in rays:
            distance = tree.ray_cast(origin, basis @ direction, reach)[3]
            if distance is not None:
                shade += (1 - distance / reach) ** 2
        amount = min(0.66, 0.94 * shade / len(rays))
        c = tint[v.index]
        c.color = (*[x * (1 - amount) for x in c.color[:3]], 1)


def eye(side, add, strip, rgb, iris):
    """Continuous curved iris, limbus and sclera without overlapping discs."""
    rng = random.Random(183)
    angles = np.arange(32) * math.tau / 32
    fibers = [rng.uniform(.69, 1.32) for _ in angles]
    last = []
    for radius, color, fiber in (
        (0., "130e0b", False), (.0025, "150e0b", False),
        (.0029, iris, True), (.0044, iris, True), (.0052, rgb(iris)*.76, True),
        (.00565, "362724", False), (.00596, "5b4b42", False),
        (.00635, "efe3ce", False), (.009, "d6c6b6", False),
        (.013, "be9a87", False), (.016, "703b34", False)
    ):
        row = []
        for j, angle in enumerate(angles):
            x = radius * math.cos(angle)
            z = radius * math.sin(angle)
            # Fit the disc to the aperture, retaining the circular pupil.
            x = max(-.01295, min(.01295, x))
            arch = math.sqrt(1 - (x/.013)**2)
            tilt = side*x*.055
            z = max(tilt-.00365*arch, min(tilt+.0039*arch, z))
            y = -.1509 + 25 * (x*x + z*z) + side*x*.18
            # The upper lid occludes the top of the eye even in shade.
            value = max(.26, min(1., 1.04 - z*100))
            if fiber:
                value *= fibers[j] * 1.45
            row.append(add((side*.030+x,y,1.6878+z),rgb(color)*value,"head"))
        if last:
            strip(last,row)
        last = row


def brows(mesh, head, face_width, spacing, hair, rgb, tube, feminine):
    """Attach the arch and fine tapered hairs to each sculpted forehead."""
    tree = surface(mesh)
    rng = random.Random(144)
    for side in (-1, 1):
        points, widths = [], []
        for t in np.linspace(0, 1, 25):
            x = side * (.012 + .045 * t)
            z = 1.704 + (.006 if feminine else .004) * math.sin(3.7*t) + .002*t
            # Match the spacing and head deformation used in mesh().
            blend = math.exp(-((abs(x)-.03)/.026)**4 - ((z-1.69)/.031)**4)
            xx = (x + side*spacing*blend) * head * face_width
            zz = 1.53 + (z-1.53)*head
            loc = tree.ray_cast((xx,-.35,zz),(0,1,0))[0]
            if loc is None:
                continue
            y = (loc.y+.05)/head-.05
            points.append((x,y-.00038,z))
            widths.append(.00028 + (.00175 if feminine else .00265)
                          * (1-t)**.62 * min(1., .6+t*6))
        if len(points)<2:
            continue
        tube(points,widths,rgb(hair)*1.3,"Brow",n=8)
        for i,p in enumerate(points[:-1]):
            x,y,z = p
            r = widths[i]
            for _ in range(4):
                base = z-r*rng.uniform(.25,1.35)
                dx = side*rng.uniform(.001,.0035)
                tip = z+r*rng.uniform(.7,1.8)
                tube([(x,y-r*.56,base),(x+dx*.38,y-r*1.04,z),
                      (x+dx,y-r*.42,tip)], [.00019,.00027,.000035],
                     rgb(hair)*rng.uniform(.67,2.1),"Brow",n=3)


def remove_brow_fibers(obj):
    """Keep the continuous arches on both smaller LODs, drop loose hairs."""
    import bmesh

    mesh = bmesh.new()
    mesh.from_mesh(obj.data)
    weights = mesh.verts.layers.deform.active
    group = obj.vertex_groups["Brow"].index
    pending = {v for v in mesh.verts if v[weights].get(group, 0) > .99}
    discard = []
    while pending:
        component = [pending.pop()]
        for vertex in component:
            for edge in vertex.link_edges:
                other = edge.other_vert(vertex)
                if other in pending:
                    component.append(other)
                    pending.remove(other)
        # Each tapered fiber has three rings with three vertices each.
        if len(component) <= 9:
            discard.extend(component)
    bmesh.ops.delete(mesh, geom=discard, context="VERTS")
    mesh.to_mesh(obj.data)
    mesh.free()
    obj.data.update()
