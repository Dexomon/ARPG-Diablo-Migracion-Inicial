"""Blender 4.3 offline inspection of ground clearance in both enemy libraries.

    blender -b -t 4 --factory-startup --python-exit-code 1 \
        -P tools/bestiary_c/flight_audit.py -- /tmp/flight.csv

A Blender frame is evaluated from the imported animation for each sample.
The scene, game, Godot importer and procedural attack layer are not running.
"""
import csv
import math
import re
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parent))
from forge import OUT, originals, source

CLIPS=('idle','walk','attack')
STEPS=60


def local(obj):
    """Blender glTF conversion, Y up to Z up, without a start-frame pose."""
    x,y,z=obj.get('translation',(0,0,0))
    sx,sy,sz=obj.get('scale',(1,1,1))
    i,j,k,w=obj.get('rotation',(0,0,0,1))
    return Matrix.LocRotScale(Vector((x,-z,y)),Quaternion((w,i,-k,j)),Vector((sx,sz,sy)))


def vertices(obj):
    data=np.empty(len(obj.data.vertices)*3,dtype=np.float32)
    obj.data.vertices.foreach_get('co',data)
    return data.reshape((-1,3))


def projected(objects,static):
    # Use actual vertices, not the 8 corners of transformed local bounds.
    # A skeleton may have a helper mesh for bone widgets. Ignore those.
    graph=bpy.context.evaluated_depsgraph_get()
    low=math.inf
    high=-math.inf
    for obj in objects:
        ev=obj.evaluated_get(graph)
        v=static[obj] if obj in static else vertices(ev)
        matrix=np.asarray(ev.matrix_world[2],dtype=np.float64)
        z=v@matrix[:3]+matrix[3]
        assert np.isfinite(z).all(),obj.name
        low=min(low,float(z.min()))
        high=max(high,float(z.max()))
    return low,high


def imported(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=bpy.context.scene
    scene.render.fps=60
    doc,_=source(path)
    status=bpy.ops.import_scene.gltf(filepath=str(path))
    assert 'FINISHED' in status,path
    objs=list(scene.objects)
    meshes=[o for o in objs if o.type=='MESH' and not o.hide_render and
            (not doc.get('skins') or o.find_armature() is not None)]
    assert meshes,path
    assert len(meshes)==sum('mesh' in n for n in doc['nodes']),(path,len(meshes))
    static={o:vertices(o) for o in meshes if not o.find_armature()}
    bases={n['name']:local(n) for n in doc['nodes'] if 'matrix' not in n}
    actions={}
    for obj in objs:
        ad=obj.animation_data
        if not ad:continue
        actions[obj]={re.split('[/_]',track.name)[-1]:track.strips[0].action
                      for track in ad.nla_tracks}
        ad.use_nla=False
        ad.action=None
    for clip in CLIPS:
        for obj,clips in actions.items():
            obj.animation_data.action=None
            if obj.type=='ARMATURE':
                for bone in obj.pose.bones:
                    bone.matrix_basis=Matrix.Identity(4)
            else:
                obj.matrix_basis=bases[obj.name]
            obj.animation_data.action=clips.get(clip)
        ranges=[a[clip].frame_range for a in actions.values() if clip in a]
        assert ranges,(path,clip)
        start=min(f[0] for f in ranges)
        end=max(f[1] for f in ranges)
        assert end>start
        samples=[]
        for i in range(STEPS+1):
            frame=start+(end-start)*i/STEPS
            scene.frame_set(int(frame),subframe=frame-int(frame))
            samples.append(projected(meshes,static))
        bottom,top=zip(*samples)
        assert min(top)>0 and all(b<a for b,a in samples),(path,clip)
        yield (clip,len(samples),round(min(bottom),5),round(max(bottom),5),
               round(max(top),5),round(max(top)-min(top),5))


def main(dest):
    rows=[]
    for original in originals():
        for label,path in [('139A.1',original),('096C',OUT/(original.stem+'.glb'))]:
            for record in imported(path):
                rows.append((label,path.stem,*record))
    with dest.open('w',encoding='utf-8',newline='') as f:
        writer=csv.writer(f,lineterminator='\n')
        writer.writerow(['library','model','clip','samples','min_feet_m','max_feet_m','max_top_m','top_span_m'])
        writer.writerows(rows)
    for label in ['139A.1','096C']:
        group=[r for r in rows if r[0]==label]
        print('HEIGHT',label,len(group),sum(r[3] for r in group),
              'min bottom',min(group,key=lambda r:r[4]),'max bottom',max(group,key=lambda r:r[5]),
              'max excursion',max(group,key=lambda r:r[7]))
    assert len(rows)==300
    # Regression envelopes in imported model space. Flying actors have a
    # different resting altitude, but a metre of clearance is never intended.
    for label,name,clip,_,bottom,clearance,_,span in rows:
        if label!='096C':
            continue
        airborne=name.removesuffix('-lod1') in ('bat','ghost','wraith')
        assert bottom>=-.06 and span<1,(name,clip,bottom,span)
        assert clearance<(.9 if airborne else .1),(name,clip,clearance)
        if clip=='walk' and name in ('spider-cave','spider-ash','matriarca-arana',
                                     'dragon-ancestral','coloso-magma','golem-frost','golem-abyss'):
            assert bottom>-.02,(name,clip,bottom)


if __name__=='__main__':
    main(Path(sys.argv[sys.argv.index('--')+1]))
