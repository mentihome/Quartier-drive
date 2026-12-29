"""PBR nodes for both Blender builds of the licensed fixture."""
import bpy


def material(output, name, size):
    mat = bpy.data.materials.new("Rocketbox_" + name)
    mat.use_nodes = True
    tree = mat.node_tree
    shader = tree.nodes["Principled BSDF"]
    for channel, socket in [("color","Base Color"),("normal","Normal"),("rough","Roughness")]:
        tex = tree.nodes.new("ShaderNodeTexImage")
        ext = "jpg" if channel == "color" else "png"
        tex.location = (-820, {"color":450,"normal":100,"rough":-250}[channel])
        tex.image = bpy.data.images.load(str(output / f"{size}_{name}_{channel}.{ext}"))
        if channel != "color":
            tex.image.colorspace_settings.name = "Non-Color"
        tex.image.pack()
        node = tex
        if channel == "normal":
            node = tree.nodes.new("ShaderNodeNormalMap")
            node.location = (-480, 100)
            node.inputs["Strength"].default_value = .7
            tree.links.new(tex.outputs["Color"], node.inputs["Color"])
        tree.links.new(node.outputs[0], shader.inputs[socket])
    return mat
