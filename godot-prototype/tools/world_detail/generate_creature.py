"""Original frost guardian, articulated sculpted mesh and five clips.
blender -b -t 2 -P tools/world_detail/generate_creature.py -- assets/edran_world_detail
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from generate import Mesh, rgb, OUT
import bpy, bmesh, math, json
from math import sin,cos,pi
from mathutils import Vector

bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
m=Mesh('frost_guardian',427);groups={}
stone=rgb('839a9e'); dark=rgb('435760');ice=rgb('94d9ec');edge=rgb('b1c9cd')
def owned(bone,fn):
    start=len(m.v);fn();groups.setdefault(bone,[]).extend(range(start,len(m.v)))
# Anatomy-aware cross-section loft with asymmetrical chipped ridges.
def loft(center,sections,col,n=10):
    rings=[]
    for i,(z,depth,width,shift) in enumerate(sections):
        ring=[]
        for j in range(n):
            a=j*2*pi/n+.13*(i%2)
            r=m.rng.uniform(.89,1.12);xx=cos(a)*depth*r;yy=sin(a)*width*r
            ring.append(m.vert((center[0]+xx+shift,center[1]+yy,center[2]+z),col,.21))
        rings.append(ring)
    m.link(rings)
def crystal(x,y,z,extent):
    m.rock((x,y,z),extent*.42,extent*.35,extent,ice,5,4,(extent*.34,0))
def torso():
    loft((0,0,0),[(.55,.20,.21,-.03),(.67,.24,.26,-.02),(.84,.19,.23,0),(.98,.27,.36,.02),(1.19,.25,.37,.015),(1.34,.16,.24,0)],stone,12)
    # Layered clavicle ridges, not independent spheres.
    for s in [-1,1]:
        m.tube([(.10,0,1.19),(.18,s*.17,1.22),(.11,s*.36,1.17)],[.062,.085,.065],edge,7,.22)
        m.tube([(.19,s*.28,.98),(.27,s*.19,.95),(.25,s*.12,.82),(.18,s*.05,.70)],[.035,.045,.037,.018],dark,6,.21)
        m.tube([(.224,s*.14,1.1),(.28,s*.09,1.02),(.26,s*.12,.93)],[.015,.021,.009],ice,5,.26)
    # inset chest medallion, irregular crystalline core and framing
    m.rock((.245,0,.96),.09,.13,.20,dark,7,5,(.01,0))
    crystal(.31,0,1.0,.17)
    for y in [-.11,.11]:
        m.tube([(.26,y,.99),(.27,y*1.4,1.05),(.24,y*.65,1.17)],[.025,.034,.018],edge,5)
    # spinal ridges, visible silhouette
    for i in range(4):
        m.rock((-.23,0,.76+i*.13),.09,.12,.13,dark,6,4,(-.055,0))
owned('spine',torso)
def pelvis():
    loft((-.015,0,0),[(.42,.18,.20,0),(.49,.24,.27,-.035),(.62,.22,.26,0),(.68,.15,.20,0)],dark)
    for s in [-1,1]:
        m.rock((.10,s*.18,.45),.15,.11,.21,stone,7,4)
owned('root',pelvis)
def head():
    loft((.06,0,0),[(1.24,.12,.105,0),(1.31,.19,.155,.02),(1.43,.20,.185,0),(1.54,.175,.165,-.02),(1.64,.105,.085,-.04)],stone,11)
    for s in [-1,1]:
        # brow plate, eye recessed in dark face and luminous thin crystal.
        m.tube([(.21,s*.015,1.49),(.257,s*.10,1.51),(.19,s*.19,1.47)],[.034,.04,.023],edge,6)
        m.tube([(.239,s*.025,1.458),(.254,s*.115,1.455)],[.029,.023],dark,7)
        m.tube([(.263,s*.035,1.46),(.268,s*.103,1.463)],[.013,.011],ice,6)
        m.rock((.15,s*.14,1.31),.09,.07,.11,dark,7,4)
    m.tube([(.246,-.075,1.35),(.265,0,1.325),(.246,.075,1.35)],[.013,.018,.013],dark,5)
    crystal(-.035,0,1.55,.15)
owned('head',head)
for s,tag in [(-1,'L'),(1,'R')]:
    def upper():
        loft((-.01,s*.43,0),[(.89,.108,.115,0),(1.03,.16,.16,0),(1.18,.165,.19,.015),(1.28,.11,.14,-.015)],stone,10)
        m.rock((-.055,s*.49,1.13),.19,.165,.22,dark,8,5,(0,s*.075))
        crystal(-.02,s*.51,1.22,.15)
        m.tube([(.13,s*.42,.99),(.16,s*.49,1.10),(.13,s*.52,1.20)],[.025,.031,.016],ice,5)
    owned('upper'+tag,upper)
    def lower():
        loft((.035,s*.49,0),[(.55,.145,.12,.04),(.65,.21,.16,.02),(.80,.185,.17,0),(.95,.10,.11,-.035)],stone,11)
        for yy in [-.105,0,.105]:
            m.tube([(.15,s*.49+yy,.65),(.25,s*.49+yy,.615),(.24,s*.49+yy,.53)],[.064,.057,.043],dark,6,.31)
        m.rock((.02,s*.49,.77),.11,.14,.15,edge,7,4)
        m.tube([(.22,s*.44,.63),(.25,s*.48,.73),(.17,s*.54,.86)],[.019,.022,.009],ice,5)
    owned('lower'+tag,lower)
    def thigh():
        loft((-.03,s*.16,0),[(.28,.11,.115,0),(.33,.15,.14,0),(.51,.16,.14,-.01),(.58,.12,.12,0)],stone,9)
        m.rock((.1,s*.16,.36),.09,.11,.13,edge,7,4)
    owned('thigh'+tag,thigh)
    def shin():
        loft((.0,s*.18,0),[(.055,.14,.13,.015),(.12,.18,.15,.02),(.24,.12,.12,0),(.36,.13,.13,0)],dark,10)
        m.rock((.1,s*.18,0),.23,.15,.17,stone,9,4,(.05,0))
        m.tube([(.19,s*.18,.13),(.13,s*.195,.22),(.15,s*.17,.31)],[.018,.024,.012],ice,5)
    owned('shin'+tag,shin)
mesh=bpy.data.meshes.new('GuardianSculpt')
mesh.from_pydata(m.v,[],m.f);mesh.update()
bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
colors=mesh.color_attributes.new(name='EDRAN_COLOR',type='FLOAT_COLOR',domain='POINT')
for i,col in enumerate(m.c):colors.data[i].color=col
mat=bpy.data.materials.new('Frozen strata');mat.use_nodes=True;nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF')
vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name=colors.name
nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.76
mesh.materials.append(mat)
ob=bpy.data.objects.new('GuardianSculpt',mesh);bpy.context.collection.objects.link(ob)
arm=bpy.data.armatures.new('FrostGuardianRig');rig=bpy.data.objects.new('FrostGuardianRig',arm);bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
def bone(name,head,tail,parent=None):
    b=arm.edit_bones.new(name);b.head=head;b.tail=tail
    if parent:b.parent=arm.edit_bones[parent]
bone('root',(0,0,.42),(0,0,.65))
bone('spine',(0,0,.58),(0,0,1.23),'root')
bone('head',(0,0,1.26),(0,0,1.62),'spine')
for s,t in [(-1,'L'),(1,'R')]:
    bone('upper'+t,(0,s*.40,1.19),(.015,s*.48,.91),'spine')
    bone('lower'+t,(.015,s*.48,.91),(.05,s*.49,.57),'upper'+t)
    bone('thigh'+t,(0,s*.16,.53),(0,s*.18,.32),'root')
    bone('shin'+t,(0,s*.18,.32),(0,s*.18,.08),'thigh'+t)
bpy.ops.object.mode_set(mode='OBJECT')
for name,indices in groups.items():
    g=ob.vertex_groups.new(name=name);g.add(indices,1,'REPLACE')
mod=ob.modifiers.new('Guardian skeleton','ARMATURE');mod.object=rig
ob.parent=rig
rig.animation_data_create()
# Five authored clips, local bone rotation. NLA names become glTF animation names.
def clip(name,length,keyposes):
    act=bpy.data.actions.new('guardian_'+name);rig.animation_data.action=act
    for frame,pose in keyposes:
        for pb in rig.pose.bones:
            pb.rotation_mode='XYZ';pb.rotation_euler=pose.get(pb.name,(0,0,0))
            pb.keyframe_insert('rotation_euler',frame=frame,group=pb.name)
    track=rig.animation_data.nla_tracks.new();track.name='guardian_'+name
    strip=track.strips.new('guardian_'+name,1,act);strip.name='guardian_'+name
    rig.animation_data.action=None
    track.mute=True
clip('idle',40,[(1,{}),(20,{'spine':(.065,0,.04),'head':(-.03,0,-.03)}),(40,{})])
clip('walk',26,[(1,{'thighL':(.24,0,0),'thighR':(-.24,0,0),'upperL':(-.18,0,0),'upperR':(.18,0,0)}),(13,{}),(26,{'thighL':(-.24,0,0),'thighR':(.24,0,0),'upperL':(.18,0,0),'upperR':(-.18,0,0)}),(40,{'thighL':(.24,0,0),'thighR':(-.24,0,0),'upperL':(-.18,0,0),'upperR':(.18,0,0)})])
clip('attack',26,[(1,{}),(9,{'spine':(-.19,0,-.37),'upperR':(-.62,0,.25),'lowerR':(-.58,0,0)}),(16,{'spine':(.22,0,.33),'upperR':(.88,0,-.25),'lowerR':(.15,0,0)}),(26,{})])
clip('defeat',32,[(1,{}),(12,{'spine':(.24,0,.25),'head':(.2,0,0),'upperR':(.3,0,0)}),(32,{'root':(1.35,0,.2),'spine':(.25,0,0),'thighL':(.15,0,0),'thighR':(.4,0,0)})])
clip('dodge',20,[(1,{}),(8,{'spine':(.24,0,.1),'thighL':(.35,0,0),'thighR':(.3,0,0),'upperL':(.35,0,0),'upperR':(.3,0,0)}),(20,{})])
for track in rig.animation_data.nla_tracks:track.mute=False
bpy.context.scene.frame_set(1)
bpy.ops.object.select_all(action='DESELECT');ob.select_set(True);rig.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.export_scene.gltf(filepath=str(OUT/'frost_guardian.glb'),export_format='GLB',use_selection=True,export_vertex_color='MATERIAL',export_animations=True,export_animation_mode='NLA_TRACKS',export_skins=True)
mesh.calc_loop_triangles()
manifest={'schema':'edran-creature-detail-1','creatureId':'frost-golem','file':'frost_guardian.glb','vertices':len(mesh.vertices),'triangles':len(mesh.loop_triangles),'bones':len(arm.bones),'clips':['guardian_'+x for x in ('idle','walk','attack','defeat','dodge')],'sourceForward':'+X'}
(OUT/'guardian.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('GUARDIAN',manifest)
