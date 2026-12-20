"""Static compatibility check for source B and an optional isolated A assembly.

Neither project is modified. Optional export to a new directory only.
This does not run the Godot engine.
"""
import argparse
from copy import deepcopy
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[3]
MODULE = 'scripts/world_v2/'
FILES = ['forest', 'ash', 'ice', 'citadel', 'abyss']
ACTIVITIES = ['crypt', 'ruins', 'caverns']
VERSIONS = ['edran-forest-recesses-1'] + [f'edran-{name}-galleries-1' for name in FILES[1:]]
RENAMES = {
    MODULE+'dungeon_layout_variants/layout_variants.gd': MODULE+'dungeon_layout_variants.gd',
    MODULE+'dungeon_layout_variants/layout_data.gd': MODULE+'dungeon_layout_variants_layout_data.gd',
    MODULE+'dungeon_room_encounters/room_encounters.gd': MODULE+'dungeon_room_encounters.gd',
}
CONSUMERS = [
    'scripts/integration/dungeon_scene_bridge.gd',
    'scripts/dungeons/dungeon_generator.gd',
    'scripts/dungeons/dungeon_validator.gd',
    'scripts/dungeons/dungeon_run.gd',
    'scripts/dungeons/dungeon_catalog.gd',
    'scripts/world/dungeon_view.gd',
    'scripts/integration/combat_bridge.gd',
]


def catalog():
    text=(ROOT/MODULE/'dungeon_layout_variants/layout_data.gd').read_text()
    return json.loads(text.split('const DATA := ')[1])


def audit(specs):
    actual=(ROOT/MODULE/'dungeon_runtime_manifest/manifest.gd').read_text()
    assert len(specs)==15
    assert 'const ACTIVITIES := ["crypt","ruins","caverns"]' in actual
    assert 'const VERSIONS := [Forest.VERSION,Ash.PLAN.version,Ice.PLAN.version,Citadel.PLAN.version,Abyss.PLAN.version]' in actual
    ids=set()
    for act,stem in enumerate(FILES):
        path=f'{MODULE}dungeon_layout_act{act+1}/{stem}.gd'
        src=(ROOT/path).read_text()
        name=stem.title()
        assert f'const {name} = preload("res://{path}")' in actual
        assert f'{act}: c = {name}.generate(id,seed,level,difficulty)' in actual
        if act:
            plan=json.loads(src.split('const PLAN := ')[1].split('\n\n')[0])
            assert plan['act']==act and plan['version']==VERSIONS[act]
            assert sorted(plan['motifs'])==sorted(ACTIVITIES)
        else:
            assert f'const VERSION := "{VERSIONS[0]}"' in src
        for i,activity in enumerate(ACTIVITIES):
            variant=f'dungeon-variant/{act}/{activity}'
            matches=[r for r in specs if r['id']==variant]
            assert len(matches)==1
            row=matches[0]
            assert type(row['act']) is int and row['act']==act
            assert row['activityId']==activity and row['returnZone']=='srm'[i]+str(act)
            assert type(row['minLevel']) is int and row['minLevel']==max(1+act*14,[1,10,20][i])
            assert len(set(row['slots']))==len(row['slots'])==5+i*2
            ids.add(variant)
    assert len(ids)==15


def consumers():
    bridge,_,validator,run,_,view,_=[(ROOT/path).read_text() for path in CONSUMERS]
    assert 'Generator.generate(activity_id,seed,level,difficulty)' in bridge
    assert 'run.configure(layout,run_id)' in bridge
    assert 'layout.version != Generator.VERSION' in validator
    assert 'var regenerated := Generator.generate(' in validator
    assert 'not Validator.validate(layout)' in run and 'not Validator.validate(layout)' in view
    assert 'return _layout.duplicate(true)' in view
    assert '"layout": _layout.duplicate(true)' in run


def variants():
    for directory in ('scripts','tests'):
        for name in [f'dungeon_layout_act{i}' for i in range(1,6)]+['dungeon_runtime_manifest']:
            yield from (ROOT/directory/'world_v2'/name).glob('*.gd')


def normalized(text):
    for old,new in RENAMES.items():
        text=text.replace(f'"res://{old}"',f'"res://{new}"')
    return text.replace('preload("layout_data.gd")','preload("dungeon_layout_variants_layout_data.gd")')


def preflight(target):
    # Audit projected paths in memory. Only import equivalent dependencies.
    files={p.relative_to(ROOT).as_posix():p.read_text() for p in variants()}
    if target!=ROOT:
        for key in [*CONSUMERS,*RENAMES]:
            dest=target/RENAMES.get(key,key)
            assert normalized((ROOT/key).read_text())==dest.read_text(),dest
        files={p:normalized(text) for p,text in files.items()}
        for key,text in files.items():
            dst=target/key
            assert not dst.exists() or dst.read_text()==text, f'overlap: {key}'
        for name in ['combat','encounter','power']:
            assert (target/'balance'/f'{name}.gd').is_file()
    refs=0
    for key,text in files.items():
        for path in re.findall(r'preload\("([^"]+)"\)',text):
            rel=path[6:] if path.startswith('res://') else (Path(key).parent/path).as_posix()
            assert rel in files or (target/rel).is_file(),(key,path)
            refs+=1
    print('source' if target==ROOT else 'assembly projection',len(files),'files',refs,'direct preloads')
    return files


def export(files,destination,assembly):
    # Refuse either project as a destination, even through a symlink.
    if any(destination.is_relative_to(root) for root in (ROOT.parent,assembly)):
        raise ValueError('use a new directory outside both projects')
    destination.mkdir(exist_ok=False)
    for rel,text in sorted(files.items()):
        path=destination/rel
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open('x',encoding='utf-8') as file:
            file.write(text)
    print('exported',len(files),'files to',destination)



def negatives(specs):
    cases=[[],specs[:-1],specs+[specs[0]]]
    for i in range(15):
        for key,val in [('id',specs[i-1]['id']),('act',False),('returnZone','s9'),
                        ('activityId','unknown'),('minLevel',0),('slots',[0]*5)]:
            other=deepcopy(specs)
            other[i][key]=val
            cases.append(other)
    for index,case in enumerate(cases):
        try:
            audit(case)
        except AssertionError:
            continue
        raise AssertionError(('accepted',index))
    print('15 identities, rejected',len(cases),'malformed catalogs in Python')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--assembled',type=Path)
    parser.add_argument('--export',type=Path,help='write just the adapted GDScript files to a new directory')
    args=parser.parse_args()
    if not __debug__:
        parser.error('assertions required, do not use -O')
    if args.export and not args.assembled:
        parser.error('--export needs --assembled')
    audit(catalog())
    negatives(catalog())
    consumers()
    preflight(ROOT)
    if args.assembled:
        target=args.assembled.resolve()
        if target==ROOT:
            parser.error('--assembled must refer to the separate assembly')
        projected=preflight(target)
        if args.export:
            export(projected,args.export.resolve(),target)
