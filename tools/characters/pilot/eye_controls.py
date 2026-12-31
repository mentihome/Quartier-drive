"""Shared Rocketbox eye pivots, lids and animation tracks."""
import math
import bpy
import bmesh
from mathutils import Quaternion, Vector


def active(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def corneas(mesh):
    # Use connected components, not the FBX eye weights. Those also touch the lids.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    todo = set(bm.verts)
    eyes = {}
    while todo:
        queue = [todo.pop()]
        region = []
        while queue:
            v = queue.pop()
            region.append(v)
            for edge in v.link_edges:
                other = edge.other_vert(v)
                if other in todo:
                    queue.append(other)
                    todo.remove(other)
        if len(region) == 73:
            name = "Gaze.L" if region[0].co.x > 0 else "Gaze.R"
            eyes[name] = [v.index for v in region]
    bm.free()
    assert set(eyes) == {"Gaze.L", "Gaze.R"}
    return eyes


def add_controls(rig, mesh, eyes):
    active(rig)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = rig.data.edit_bones
    for name in ("Gaze.L", "Gaze.R", "LidRaise"):
        position = Vector((0., -.08, 1.63))
        if name in eyes:
            # Fit the centre of curvature, not the centre of the visible hemisphere.
            import numpy as np
            points = np.array([mesh.vertices[i].co[:] for i in eyes[name]])
            coefficients = np.c_[2*points, np.ones(len(points))]
            position = Vector(np.linalg.lstsq(coefficients, (points**2).sum(axis=1), rcond=None)[0][:3])
        bone = bones.new(name)
        bone.head = position
        bone.tail = position + Vector((0., 0., .02))
        bone.parent = bones["head"]
    bpy.ops.object.mode_set(mode="OBJECT")


def tracks(rig):
    for action in bpy.data.actions:
        lo, hi = action.frame_range
        # Existing dialogue and movement clocks are authoritative.
        for name in ("Gaze.L", "Gaze.R"):
            basis = rig.data.bones[name].matrix_local.to_quaternion()
            keys = [(0, 0, 0), (.24, 1, .3), (.55, 1, .3), (.64, -.6, .2), (1, 0, 0)]
            if action.name == "Talk":
                keys = [(0,0,0), (.12,0,0), (.16,-4,1), (.29,-4,1),
                        (.33,.4,0), (.63,0,0), (.68,3.2,.5), (.75,3,.5), (.8,0,0), (1,0,0)]
            elif action.name == "Idle":
                keys = [(0,0,0), (.18,0,0), (.21,4,1), (.36,4,.8), (.39,0,0),
                        (.61,0,0), (.66,-3,.5), (.78,-3,.5), (.81,0,0), (1,0,0)]
            elif action.name in ("Pickup","PutDown","Grill","Carry"):
                keys = [(0,0,0), (.14,-1,4), (.49,-1,5), (.54,2,5), (.85,1,4), (1,0,0)]
            for axis in range(4):
                curve = action.fcurves.new(f'pose.bones["{name}"].rotation_quaternion',
                                            index=axis, action_group=name)
                for t, yaw, pitch in keys:
                    q = Quaternion((0,0,1), math.radians(yaw)) @ Quaternion((1,0,0), math.radians(pitch))
                    q = basis.inverted() @ q @ basis
                    curve.keyframe_points.insert(round(lo+t*(hi-lo)), q[axis]).interpolation = "LINEAR"
        for axis in range(3):
            path = 'pose.bones["Blink"].location'
            blink = action.fcurves.find(path, index=axis)
            lower = action.fcurves.new('pose.bones["LidRaise"].location',index=axis,action_group="LidRaise")
            for k in blink.keyframe_points:
                lower.keyframe_points.insert(k.co.x, k.co.y*(-1.19 if axis==1 else 2.))
                k.co.y *= 1.90 if axis == 1 else 3.25
            blink.update()
