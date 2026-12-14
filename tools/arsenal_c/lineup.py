"""Render a static fitting sheet from a distribution that contains the D rigs."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Matrix, Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
root = Path.cwd()
arsenal = Path(__file__).resolve().parents[2] / 'assets/edran_arsenal_c'
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 6
scene.cycles.use_denoising = False
scene.render.resolution_x, scene.render.resolution_y = 2100, 640
scene.render.resolution_percentage = 100
scene.world = bpy.data.worlds.new('Taller')
scene.world.color = (.44, .46, .52)
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.render.image_settings.file_format = 'JPEG'
scene.render.image_settings.quality = 94
bestiary = '--bestiary' in sys.argv
filename = 'criaturas.jpg' if bestiary else 'clases.jpg'
scene.render.filepath = str(arsenal.parents[1] / 'docs/arsenal_c' / filename)
bpy.ops.object.camera_add(location=(0,-20,5.2), rotation=(math.pi/2-.21,0,0))
camera = bpy.context.object
camera.data.type = 'ORTHO'
camera.data.ortho_scale = 14.85
scene.camera = camera
for angle, power, color in [((.64, -.45, -.4), 5, (1, .87, .73)),
                             ((1.23, .25, 2.76), 4, (.54, .83, 1))]:
    bpy.ops.object.light_add(type='SUN', rotation=angle)
    sun = bpy.context.object.data
    sun.energy = power
    sun.color = color
    sun.angle = .34


def load(file):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(file))
    return list(set(bpy.data.objects)-before)


def trim(file, matrix):
    obj = next(o for o in load(file) if o.type == 'MESH')
    obj.matrix_world = matrix


def label(text, x, z, size):
    bpy.ops.object.text_add(location=(x,-1.5,z), rotation=(math.pi/2-.21,0,0))
    obj = bpy.context.object
    obj.data.body = text
    obj.data.align_x = 'CENTER'
    obj.data.align_y = 'CENTER'
    obj.data.size = size
    obj.data.space_character = 1.16
    mat = bpy.data.materials.new("Tipo")
    mat.use_nodes = True
    shader = mat.node_tree.nodes.new('ShaderNodeEmission')
    shader.inputs[0].default_value = (1.32, .84, .42, 1)
    mat.node_tree.links.new(shader.outputs[0], mat.node_tree.nodes["Material Output"].inputs[0])
    obj.data.materials.append(mat)


def place(anchor, pos, axis, angle, scale=1):
    rot = Matrix.Rotation(angle, 4, axis)
    # Compensate for the source rig's conversion from art units to metres.
    inv = Matrix.Diagonal([scale/s for s in anchor.matrix_world.to_scale()] + [1])
    return anchor.matrix_world @ Matrix.Translation(pos) @ rot @ inv


lineup = [('guerrero','hacha_0'), ('cazador','arco_1'), ('asesino','garras_2'),
          ('paladin','maza_0'), ('nigromante','guadana_2'), ('monje','nudillos_0'),
          ('arcanista','baculo_1')]
creatures = [
    ("goblin-forest", "goblin", (.6, 3.82), "TRASGO"),
    ("skeleton-citadel", "skeleton", (.2, 3.6), "ESQUELETO"),
    ("spider-cave", "spider", (-4.2, 6.24), "ARAÑA"),
    ("golem-abyss", "golem", (.3, 4.57), "GÓLEM"),
    ("senor-vacio", "void", (-.3, 5.48), "SEÑOR DEL VACÍO"),
    ("dragon-ancestral", "dragon", (2.05, 2.31), "DRAGÓN"),
]
if bestiary:
    scene.camera.data.ortho_scale = 18
    scene.camera.location.z += .25
for i, entry in enumerate(creatures if bestiary else lineup):
    if bestiary:
        key, part, (dx, height), title = entry
        x = (i-2.5)*2.83
        label(title, x, -1.02, .19)
        actors = load(root/f'assets/edran_creatures/{key}.gltf')
        stage = bpy.data.objects.new("Actor", None)
        scene.collection.objects.link(stage)
        stage.location.x = x
        stage.rotation_euler.z = -1.04
        if part in ('void','dragon'):
            stage.scale *= .73
        for obj in actors:
            if obj.parent is None:
                obj.parent = stage
        bpy.context.view_layer.update()
        socket = 'abdomen' if part == 'spider' else 'head'
        n = next(o for o in actors if o.name.split('.')[0] == socket)
        matrix = n.matrix_world @ Matrix.Translation((dx,0,height)) @ Matrix.Rotation(math.pi/2,4,'Z')
        trim(arsenal/'criaturas'/f'{part}.glb', matrix @ Matrix.Scale(16,4))
    else:
        cls, weapon = entry
        x = (i-3)*2.05
        label(cls.upper().replace("PALADIN", "PALADÍN"), x, -.84, .157)
        is_rig = cls == 'guerrero'
        path = 'assets/models/warrior_reference.glb' if is_rig else f'assets/edran_creatures/class-{cls}.gltf'
        actors = load(root/path)
        stage = bpy.data.objects.new("Actor", None)
        scene.collection.objects.link(stage)
        stage.location.x = x
        stage.rotation_euler.z = .42 if is_rig else -math.pi/2 + (-.91 if cls == "cazador" else .97)
        for obj in actors:
            if obj.name.startswith(('weapon-', 'eq_weapon_mandoble')):
                for old in [obj, *obj.children_recursive]:
                    old.hide_render = True
            if obj.parent is None:
                obj.parent = stage
        bpy.context.view_layer.update()
        by_name = {obj.name.split('.')[0]: obj for obj in actors}
        if is_rig:
            trim(arsenal/(weapon+'.glb'), place(by_name["socket_hand_R"], (0,0,0), 'X', .81) @ Matrix.Rotation(1.07,4,'Z'))
            trim(arsenal/'insignias'/f'{cls}.glb', place(by_name["socket_chest"], (0,.374,-.08), 'Z', 0))
        else:
            trim(arsenal/'insignias'/f'diadema_{cls}.glb', place(by_name['head'],
                 (-.44,0,4.66),'Z',math.pi/2))
            for side in (1,-1):
                trim(arsenal/'insignias'/f'hombro_{cls}.glb', place(by_name['armR' if side == 1 else 'armL'],
                     (0,-.45*side,1.36),'Z',math.pi/2))
            hands = ['handR']
            tilt, scale = -.64, 1
            if cls == 'cazador':
                hands, tilt, scale = ['handL'], -.65, .79
            if cls in ('monje','asesino'):
                hands, tilt, scale = ['handR','handL'], -1.53, .84
            for hand in hands:
                trim(arsenal/(weapon+'.glb'), place(by_name[hand], (.72,0,-.65), 'Y', -tilt, scale))
            trim(arsenal/'insignias'/f'{cls}.glb', place(by_name['torso'],
                 (-4.25 if 'capa' in by_name else -3.7,0,5.7), 'Z', -math.pi/2))
    bpy.ops.mesh.primitive_cylinder_add(vertices=28, radius=.895, depth=.14, location=(x,0,-.088))
    base = bpy.context.object
    mat = bpy.data.materials.new("Pizarra")
    mat.diffuse_color = (.054,.063,.102,1)
    base.data.materials.append(mat)
    bevel = base.modifiers.new("Canto", 'BEVEL')
    bevel.width = .034
    bevel.segments = 3
heading = "B E S T I A R I O" if bestiary else "S I E T E    C L A S E S"
label("E D R A N    /    "+heading, 0, 3.28 if bestiary else 2.525, .24)
bpy.ops.mesh.primitive_plane_add(size=200, location=(0,0,-.164))
mat = bpy.data.materials.new("Fondo")
mat.diffuse_color = (.012,.014,.026,1)
bpy.context.object.data.materials.append(mat)
bpy.ops.render.render(write_still=True)
