"""Blender 4.3 background render. Camera views the imported GLBs, no game required."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).parent))
from generate import OUT, FAMILIES

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 8
scene.cycles.use_denoising = False
scene.render.resolution_x = 2160
scene.render.resolution_y = 1260
scene.render.resolution_percentage = 100
scene.world = bpy.data.worlds.new("Noche")
scene.world.color = (.33, .38, .49)
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.render.image_settings.file_format = 'JPEG'
scene.render.image_settings.quality = 94
scene.render.filepath = str(OUT.parents[1] / "docs/arsenal_c/galeria.jpg")
bpy.ops.object.camera_add(location=(0, -25, 0), rotation=(math.pi/2, 0, 0))
scene.camera = bpy.context.object
scene.camera.data.type = 'ORTHO'
scene.camera.data.ortho_scale = 16.2
for angle, energy, color in [((.6, -.32, -.55), 5, (1, .86, .72)),
                              ((1.4, .05, 1.2), 2, (.68, .8, 1))]:
    bpy.ops.object.light_add(type='SUN', rotation=angle)
    light = bpy.context.object.data
    light.energy = energy
    light.color = color
    light.angle = .22


def surface(color):
    mat = bpy.data.materials.new("Tinta")
    mat.use_nodes = True
    shader = mat.node_tree.nodes.new('ShaderNodeEmission')
    shader.inputs[0].default_value = (*color, 1)
    mat.node_tree.links.new(shader.outputs[0], mat.node_tree.nodes["Material Output"].inputs[0])
    return mat


def panel(x, z, width, height, color, y=2.0):
    bpy.ops.mesh.primitive_plane_add(location=(x, y, z), rotation=(math.pi/2, 0, 0))
    obj = bpy.context.object
    obj.scale = (width/2, height/2, 1)
    obj.data.materials.append(surface(color))


def label(text, x, z, size, color, space=1.1):
    bpy.ops.object.text_add(location=(x, -.85, z), rotation=(math.pi/2, 0, 0))
    obj = bpy.context.object
    obj.data.body = text
    obj.data.align_x = 'CENTER'
    obj.data.align_y = 'CENTER'
    obj.data.size = size
    obj.data.space_character = space
    obj.data.materials.append(surface(color))


gold = (1.5, .94, .48)
panel(0, 0, 18, 11, (.008, .009, .019), 3)
label("E D R A N", 0, 4.21, .48, gold, 1.3)
label("A R S E N A L   •   3 3   M O D E L O S", 0, 3.76, .161, (.63, .71, .91))
for sign in (-1, 1):
    panel(sign*4.83, 4.2, 5.54, .014, gold)
names = "Mandoble Martillo Hacha Maza Daga Garras Nudillos Arco Báculo Guadaña Varita".split()
for col, key in enumerate(FAMILIES):
    x = (col-5)*1.31+.59
    label(names[col].upper(), x, 3.18, .156, gold)
    for v, name in enumerate(("ALBA", "MAREA", "ECLIPSE")):
        z = 1.68-v*2.37
        tint = [(1.35, .52, .16), (.22, 1.24, 1.55), (1.2, .36, 1.1)][v]
        if not col:
            label(name, -7.38, z, .165, tint)
            panel(-7.38, z-.22, .61, .016, tint)
        panel(x, z, 1.26, 2.31, [(.036, .021, .027), (.012, .034, .05), (.032, .017, .042)][v])
        bpy.ops.import_scene.gltf(filepath=str(OUT / f"{key}_{v}.glb"))
        obj = next(o for o in bpy.context.selected_objects if o.type == 'MESH')
        obj.rotation_euler.z += .37
        obj.rotation_euler.x += .13
        bpy.context.view_layer.update()
        bounds = [obj.matrix_world @ vert.co for vert in obj.data.vertices]
        lo = Vector(map(min, zip(*bounds)))
        hi = Vector(map(max, zip(*bounds)))
        zoom = min(1.03/(hi.x-lo.x), 1.96/(hi.z-lo.z))
        obj.scale *= zoom
        obj.location = Vector((x, 0, z)) - (hi+lo)*zoom*.5
bpy.ops.render.render(write_still=True)
