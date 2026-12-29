"""Blender 4.3 --background --python tools/garage_scooter.py. Metres, no external assets."""
from math import cos, sin, pi, tau
from pathlib import Path

import bpy
from mathutils import Vector


bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'game/world/cup/Garage.glb'
black, rubber, silver = '292e38', '1e2028', 'bfd2de'
teal, gold, coral = '119b99', 'fbbd4c', 'ee4733'
parts = []


def space(point):
    x, y, z = point
    return Vector((x, -z, y))


def finish(tint, bevel=0):
    part = bpy.context.object
    if bevel:
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        rounding = part.modifiers.new('Radius', 'BEVEL')
        rounding.width = bevel
        rounding.segments = 3
        bpy.ops.object.modifier_apply(modifier=rounding.name)
    mesh = part.data
    color = mesh.color_attributes.new(name='Lack', type='FLOAT_COLOR', domain='POINT')
    for c in color.data:
        c.color_srgb = tuple(v/255 for v in bytes.fromhex(tint)) + (1.,)
    parts.append(part)


def beam(a, b, radius, tint, sides=12):
    a, b = space(a), space(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=sides, radius=radius, depth=(b-a).length,
                                      location=(a+b)*.5)
    part = bpy.context.object
    part.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    finish(tint)


def block(pos, size, tint, bevel=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=space(pos))
    bpy.context.object.dimensions = tuple(abs(x) for x in space(size))
    finish(tint, bevel)


def join(label):
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    result = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    result.name = result.data.name = label
    parts.clear()


def axle(y, z, half, radius, tint):
    beam((-half, y, z), (half, y, z), radius, tint, 20)


# A single rolling wheel instanced at both axles in Godot.
for radius, thickness, tint in [(.088, .022, rubber), (.066, .009, gold)]:
    bpy.ops.mesh.primitive_torus_add(major_radius=radius, minor_radius=thickness,
                                    major_segments=32, minor_segments=10, rotation=(0, pi/2, 0))
    finish(tint)
for i in range(7):
    a = i*tau/7
    beam((0, 0, 0), (0, .068*cos(a), .068*sin(a)), .006, silver, 6)
axle(0, 0, .03, .024, teal)
axle(0, 0, .045, .011, silver)
join('Wheel')

# Deck and curved mudguard with tail reflector.
block((0, .084, .005), (.165, .044, .61), teal, .014)
block((0, .109, .005), (.148, .008, .565), black, .003)
for i in range(-9, 10):
    block((0, .113, i*.028), (.118, .0015, .005), '505462')
for sign in [-1, 1]:
    block((sign*.082, .089, 0), (.003, .011, .48), gold)
    beam((sign*.05, .08, .24), (sign*.039, .11, .405), .014, black)
    beam((sign*.065, .087, -.25), (0, .245, -.385), .019, teal)
for i in range(17):
    a = -.91 + i*.125
    block((0, .11+.132*sin(a+pi/2), .405+.132*sin(a)),
          (.065, .022, .019), coral if i > 14 else black, .004)
join('Deck')

# Lower fork and telescoping T-bar have independent origins.
for sign in [-1, 1]:
    beam((sign*.038, .11, 0), (sign*.038, .24, .022), .014, teal)
axle(.24, .022, .051, .024, black)
beam((0,.225,.022), (0,.68,.057), .024, teal)
beam((0,.31,.028), (0,.34,.031), .025, gold)
beam((0,.65,.055), (0,.68,.057), .029, black)
join('Fork')

beam((0,-.48,-.037), (0,0,0), .017, silver)
axle(0, 0, .302, .014, black)
for sign in [-1, 1]:
    beam((sign*.166,0,0), (sign*.309,0,0), .024, black)
    for i in range(7):
        p = sign*(.176+i*.021)
        beam((p,0,0), (p+sign*.006,0,0), .025, gold if i in (0,6) else '475363')
    beam((sign*.145,0,0), (sign*.18,-.045,-.04), .007, silver)
    beam((sign*.18,-.045,-.04), (sign*.265,-.05,-.03), .006, silver)
block((0,0,0), (.085,.061,.06), teal, .012)
block((0,0,-.032), (.061,.031,.012), 'fff4cc', .005)
beam((-.105,0,0), (-.105,.041,0), .026, gold)
join('Bar')

bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True,
                          export_materials='NONE', export_vertex_color='ACTIVE',
                          export_all_vertex_colors=True, export_animations=False,
                          export_extras=False)
