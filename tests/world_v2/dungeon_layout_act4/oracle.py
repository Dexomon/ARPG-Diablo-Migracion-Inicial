import json
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'dungeon_layout_act2'))
from reference import DIR,distances,run

# Verify the geometry before orientation. Contacts must be joined through
# the new cells alone, with no possible shortcut along adjacent mouths.
src=(DIR/'dungeon_layout_act4/citadel.gd').read_text()
plan=json.loads(src.split('const PLAN := ')[1].split('\n\n')[0])
for motifs in plan['motifs'].values():
    kinds=set()
    for motif in motifs:
        rows=motif['rows']
        cells=[(x,y) for y,row in enumerate(rows) for x,c in enumerate(row) if c=='#']
        mouths=[(x,-1) for x,y in cells if y==0]
        kinds.add(len(mouths))
        route=distances(set(cells+mouths),mouths[0])
        assert len(route)==len(cells)+len(mouths)
        if len(mouths)==2:
            assert route[mouths[-1]]>=4
        else:
            assert route[cells[-1]]>=3
    assert kinds=={1,2}

run(4,'citadel')
