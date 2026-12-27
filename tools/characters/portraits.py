"""Render the same five framing presets for either generation of the adult rig."""

import bpy as b
import sys
from mathutils import Vector
from pathlib import Path
from math import sin, cos, radians

dest = Path(sys.argv[-1])
dest.mkdir(exist_ok=True, parents=True)
s = b.context.scene
s.render.engine = "CYCLES"
s.cycles.samples = 16
s.cycles.use_denoising = False
s.render.resolution_percentage = 100
s.render.resolution_x = 640
s.render.resolution_y = 800
s.world = b.data.worlds.new("Studio")
s.world.color = (0.19, 0.21, 0.24)
body = next(o for o in s.objects if o.type == "ARMATURE")
body.animation_data_create().action = b.data.actions["Idle"]
s.frame_set(1)
for pos, power, size, color in [
    ((-1.5, -2, 3.1), 95, 1.9, (1, 0.88, 0.75)),
    ((2, -1, 1.8), 41, 2, (0.73, 0.85, 1)),
    ((0.8, 1.2, 2.5), 110, 1, (1, 0.85, 0.72)),
]:
    b.ops.object.light_add(type="AREA", location=pos)
    lamp = b.context.object
    lamp.data.energy = power
    lamp.data.color = color
    lamp.data.shape = "DISK"
    lamp.data.size = size
    lamp.rotation_euler = (
        (Vector((0, 0, 1.4)) - lamp.location).to_track_quat("-Z", "Y").to_euler()
    )
b.ops.object.camera_add()
c = s.camera = b.context.object
c.data.type = "ORTHO"
for name, angle, z, scale in [
    ("front", 0, 1.68, 0.38),
    ("body", 0, 0.93, 2.04),
    ("side", 90, 1.68, 0.42),
    ("three", 38, 1.68, 0.41),
    ("cloth", 20, 1.18, 0.74),
]:
    a = radians(angle)
    target = Vector((0, -0.045, z))
    c.location = target + Vector((sin(a) * 3, -cos(a) * 3, 0.025))
    c.rotation_euler = (target - c.location).to_track_quat("-Z", "Y").to_euler()
    c.data.ortho_scale = scale
    s.render.filepath = str(dest / (name + ".png"))
    b.ops.render.render(write_still=True)
