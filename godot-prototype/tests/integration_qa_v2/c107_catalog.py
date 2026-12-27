"""Cross-check shipped world data, paths, declared assets and candidate geometry."""
from collections import Counter
from tempfile import TemporaryDirectory
from pathlib import Path
import json
from c105_forest import ROOT, WORLD, load_reference


def data(path,key='DATA'):
    return json.JSONDecoder().raw_decode(path.read_text().split('const '+key+' := ')[1])[0]


def reaches(hub,zone,act,world):
    seen={hub}
    for _ in world['regions']:
        for a,b in world['edges']:
            if a in seen or b in seen:
                seen.update(v for v in (a,b) if world['regions'].get(v,{}).get('actIndex')==act)
    return zone in seen


world=data(WORLD/'world_data.gd')
variants={v['id']:v for v in data(WORLD/'dungeon_variants/variant_data.gd')}
stories=data(WORLD/'dungeon_objective_pool/objectives.gd','STORIES')
assert data(ROOT/'scripts/integration_c/c107_catalog.gd','SMOKED_VERSIONS')=={}
assert Counter(row[0] for row in stories.values())=={'relic':5,'guardian':5,'clear':5}
assets=ROOT/'assets/edran_world_textures'
with TemporaryDirectory() as tmp:
    ref=load_reference(Path(tmp))
    assert len(ref.specs)==len(variants)==15 and {s['id'] for s in ref.specs}==variants.keys()==stories.keys()
    assert Counter(s['act'] for s in ref.specs)=={i:3 for i in range(5)}
    totals=Counter()
    for spec in ref.specs:
        v=variants[spec['id']]
        act=spec['act']
        assert all(spec[key]==v[key] for key in ('act','returnZone','activityId','minLevel'))
        region=world['regions'][spec['returnZone']]
        hub=region['hubId']
        assert region['actIndex']==act and hub==f'hub/act-{act}' and hub in world['hubs']
        assert reaches(hub,region['id'],act,world)
        biome=region['biome']
        for tile in (biome+'_ground','stone' if act==0 else biome+'_stone'):
            for folder in (assets,assets/'normals'):
                assert (folder/(tile+'.png')).read_bytes()[:8]==b'\x89PNG\r\n\x1a\n'
        script=WORLD/f'dungeon_layout_act{act+1}'/(ref.FILES[act]+'.gd')
        plan=data(script,'PLAN')['motifs'] if act else data(script,'SHAPES')
        for seed in [*range(29),4294967295]:
            totals[ref.check(spec,seed,plan[spec['activityId']])]+=1
    assert sum(totals.values())==450
    print('107C: 15 origins, 5 acts, 450 base geometries:',dict(totals),'0 promoted')
