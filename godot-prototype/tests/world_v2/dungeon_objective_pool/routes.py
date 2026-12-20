"""Independent connectivity check on the existing geometry reference."""
from collections import Counter
from pathlib import Path
import json
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'dungeon_runtime_manifest'))
from sweep import DIR,baseline,branch,distances,forest,specs,templates

text=(DIR/'dungeon_objective_pool/objectives.gd').read_text()
stories=json.loads(text.split('const STORIES := ')[1].split('\n\n')[0])
assert len(stories)==len(specs)==len({s[1] for s in stories.values()})==15
assert all(len(s)==4 and all(s) for s in stories.values())
counts=Counter()
for act in range(5):
    assert {stories[s['id']][0] for s in specs if s['act']==act}=={'guardian','clear','relic'}
    for spec in (s for s in specs if s['act']==act):
        kind=stories[spec['id']][0]
        plan=templates(act)[spec['activityId']]
        for seed in [*range(32),1337,2026,4294967295]:
            data=baseline(spec,seed,seed%4)
            rooms,centers,floor,_,_,spawns,_=data
            original=floor.copy()
            for i in range(1,len(rooms)-1):
                if not act:
                    floor.update(forest(data,i,seed,plan))
                else:
                    for j in range(len(plan)):
                        cells=branch(data,i,seed,plan[(i-1+j)%len(plan)]['rows'])
                        if cells:
                            floor.update(cells)
                            break
            goals={'guardian':{spawns[-1]},'clear':set(spawns),'relic':floor-original}[kind]
            assert goals and goals<=distances(floor,centers[0]).keys()
            assert goals<=distances(floor,centers[-1]).keys()
            if kind=='relic':
                assert not goals.intersection(spawns)
            counts[kind]+=1
print('reachable with return before optional ice links',dict(counts))
