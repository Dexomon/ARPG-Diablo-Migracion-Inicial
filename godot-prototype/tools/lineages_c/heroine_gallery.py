"""Blender 4.3 -b -t 4 -P tools/lineages_c/heroine_gallery.py. Offline rig study."""
import ast
import bpy
import json
import sys
import math
from mathutils import Matrix
from pathlib import Path

root=Path(__file__).resolve().parents[2]
out=root/'docs/lineages_c'
bpy.ops.wm.read_factory_settings(use_empty=True)
for name in ['edran_towns_c/wardrobe','edran_lineages_c/kin','edran_lineages_c/heroines']:
    bpy.ops.import_scene.gltf(filepath=str(root/'assets'/(name+'.glb')))
vesper='--vesper' in sys.argv
attire=vesper or '--attire' in sys.argv
if attire:
    bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_lineages_c/battle_attire.glb'))
parts={o.name:o.data for o in bpy.data.objects if o.type=='MESH'}
assert len(parts)==207+(66 if attire else 0)
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob,do_unlink=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=6
scene.cycles.use_denoising=False
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Sky')
scene.world.color=(.38,.46,.55)
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.image_settings.file_format='JPEG'
scene.render.image_settings.quality=93
scene.render.resolution_y=1690
scene.render.resolution_x=2100
bpy.ops.object.camera_add(location=(0,-18,1.65),rotation=(math.pi/2-.09,0,0))
cam=bpy.context.object
cam.data.type='ORTHO'
scene.camera=cam
for angle,energy,col in [((.99,-.42,-.48),6.4,(1,.84,.69)),((1.17,.3,2.74),8,(.41,.91,1)),((1.28,.08,.68),2,(.84,.90,1))]:
    bpy.ops.object.light_add(type='SUN',rotation=angle)
    light=bpy.context.object.data
    light.energy=energy
    light.color=col
    light.angle=.42


def table(path,name):
    code=(root/'scripts'/path).read_text().split('const '+name+' := ')[1]
    return ast.literal_eval(code.split('\nconst ')[0].split('\n\n')[0].strip())


looks=table('integration_c/encargo_lineages.gd','LOOKS')
styles=table('character/appearance.gd','STYLES')
armor=table('character/appearance.gd','EQUIPPED')
basic=table('hero_motion_c/takes.gd','BASIC')
takes=table('hero_motion_c/takes.gd','TAKES')
labels=['Guerrera','Cazadora','Arcanista','Paladina','Asesina','Nigromante','Monja']
mats={}


def paint(key):
    if key not in mats:
        m=bpy.data.materials.new(key)
        m.diffuse_color=[(c/255)**2.2 for c in bytes.fromhex(key)]+[1]
        m.roughness=.64
        mats[key]=m
    return mats[key]


def label(x,z,title,size):
    bpy.ops.object.text_add(location=(x,-.78,z),rotation=(math.pi/2-.09,0,0))
    ob=bpy.context.object
    ob.data.body=title
    ob.data.size=size
    ob.data.space_character=1.08
    ob.data.align_x='CENTER'
    ob.data.align_y='CENTER'
    ob.data.materials.append(paint('ffdb90'))


def cube(y,z,d,h,key):
    bpy.ops.mesh.primitive_cube_add(location=(0,y,z))
    ob=bpy.context.object
    ob.dimensions=(20,d,h)
    ob.visible_shadow=False
    ob.data.materials.append(paint(key))


def turn(angle,axis): return Matrix.Rotation(math.radians(angle),4,axis)


tr=Matrix.Translation


def pose(key,cls,x,z,angle,fight,costume=""):
    row=looks[key]
    p=styles[cls]
    atlas=cls.replace('í','i')
    colors=p[11:]
    if key!='human': colors[:2]=[row['skin'][0],row['hair'][0]]
    palette=[colors[i] for i in (0,1,2,4,3)]+['543323','efbc63','f5e4bf','1e1721','843f37',colors[5],'5ff1e0',colors[8],'be8853','94462c','a7b6c0']
    build=p[2] if key=='human' else row['build']
    width=[1,1.14,.91][build]*(1.09 if key in ['durgan','gharok'] else 1)
    base=tr((x,0,z))@turn(angle,'Z')@Matrix.Diagonal((width,1,1,1))

    def piece(name,matrix):
        mesh=parts[name].copy()
        mesh.materials.clear()
        for color in palette:mesh.materials.append(paint(color))
        coords=mesh.uv_layers[0].data
        for face in mesh.polygons:face.material_index=int(coords[face.loop_start].uv[0]*16)
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
        obj.matrix_world=base@matrix

    k=takes[basic[cls]][2] if fight else [0,0,0,0,0,12,10,0,12,10,0,0,0,0,0]
    hips=tr((0,0,.87+k[-1]))
    trunk=hips@turn(k[2],'Z')@turn(k[1],'X')@turn(k[3],'Y')
    head=trunk@tr((0,-.008,.598))@turn(-k[2]*.66,'Z')@turn(-k[1]*.56,'X')
    if key=='grivak': head=head@Matrix.Scale(1.17,4)
    female=not costume or costume.startswith('f')
    if costume:
        piece(costume+'Body'+str(build),trunk)
        piece(costume+'Top'+atlas,trunk)
        piece('clasp0',trunk)
    else:
        piece('tunic'+str(build),trunk)
        piece(atlas+'Coat'+str(armor[cls][1] if fight else p[3]),trunk)
    hem='fvesperHem' if costume=='fvesper' else ('hem' if female else 'lower')
    piece(hem+str(p[4]),hips)
    tail=key+'Tail' in parts
    if not costume: piece('detail'+str(4 if tail and p[9]==8 else p[9]),trunk)
    if female: piece(key+'Face'+str(p[0] if key=='human' else 0),head)
    else: piece('face'+str(p[0]) if key=='human' else key+'Head',head)
    if key=='human':piece(('cut' if female and p[1]<4 else 'haircut')+str(p[1]),head)
    if key+'Mantle' in parts and not fight:piece(key+'Mantle',trunk)
    if tail:piece(key+'Tail',hips@tr((0,.118,.04)))
    for n,side in enumerate([-1,1]):
        a,b,c=k[4+3*n:7+3*n]
        arm=trunk@tr((side*.245,0,.49))@turn(-a,'X')@turn(-side*c,'Y')
        wrist=arm@tr((0,0,-.30))@turn(-b,'X')
        thigh=hips@tr((side*.107,0,0))@turn(-k[10+n*2],'X')
        shin=thigh@tr((0,0,-.39))@turn(k[11+n*2],'X')
        foot=shin@tr((0,0,-.36))@turn(k[10+n*2]-k[11+n*2],'X')
        piece((costume+'Arm' if costume else atlas+'Sleeve')+str(int(fight)),arm)
        piece('wrist'+str(2 if fight else p[5]),wrist)
        piece('leg'+str(armor[cls][3] if fight else p[6]),thigh)
        piece('calf'+str(armor[cls][4] if fight else p[7]),shin)
        piece('vaelunHoof' if key=='vaelun' and not fight else 'shoe'+str(armor[cls][5] if fight else p[8]),foot)


if vesper:
    scene.render.resolution_x=2030
    scene.render.resolution_y=1680
    cam.data.ortho_scale=11.25
    cam.location.z=1.68
    cube(2,0,.1,15,'19332f')
    label(0,4.07,'E D R A N    /    V Í S P E R A',.238)
    for r,angle in enumerate([0,82,165]):
        z=1.36-2.61*r
        cube(0,z-.18,1.45,.36,'15232b')
        cube(-.741,z-.015,.018,.019,'bf9752')
        for i,cls in enumerate(styles):
            x=(i-3)*1.52
            pose('human',cls,x,z,angle,False,'fvesper')
            label(x,z-.164,labels[i],.148)
    scene.render.filepath=str(out/'vispera.jpg')
    bpy.ops.render.render(write_still=True)

elif attire:
    scene.render.resolution_x=2040
    scene.render.resolution_y=2020
    cam.data.ortho_scale=10.9
    cam.location.z=1.16
    cube(2,0,.1,15,'19332f')
    label(0,4.02,'E D R A N    /    A R E N A',.207)
    label(0,-.753,'S O L S T I C I O',.146)
    for r,costume in enumerate(['marena','farena','msun','fsun']):
        z=1.79-2.215*r-(.24 if r>=2 else 0)
        cube(0,z-.102,1.45,.204,'15232b')
        cube(-.741,z-.015,.018,.019,'bf9752')
        for i,cls in enumerate(styles):
            pose('human',cls,(i-3)*1.47,z,10 if i%2 else -10,False,costume)
            label((i-3)*1.47,z-.124,cls.capitalize() if r%2==0 else labels[i],.115)
    scene.render.filepath=str(out/'atuendos.jpg')
    bpy.ops.render.render(write_still=True)

for study in (() if attire else (False,True)):
    for obj in list(bpy.data.objects):
        if obj.type in ('MESH','FONT'):bpy.data.objects.remove(obj,do_unlink=True)
    columns=7 if study else 6
    cam.data.ortho_scale=11.25
    cube(2,0,.1,15,'19332f')
    label(0,4.02,'E D R A N    /    '+('CLASES     +     POSTURAS' if study else 'DIECIOCHO LINAJES'),.221)
    for r in range(3):
        z=1.32-2.61*r
        cube(0,z-.18,1.45,.36,'15232b')
        cube(-.741,z-.015,.018,.025,'bf9752')
        for i in range(columns):
            x=(i-(columns-1)/2)*(10.76/columns)
            number=r*columns+i
            key='human' if study else list(looks)[number]
            cls=list(styles)[i if study else number%7]
            angle=[0,90,47][r] if study else (16 if i%2 else -16)
            pose(key,cls,x,z,angle,study and r==2)
            label(x,z-.164,labels[i] if study else looks[key]['name'],.148)
    scene.render.filepath=str(out/('clases-f.jpg' if study else 'linajes-f.jpg'))
    bpy.ops.render.render(write_still=True)
