"""Measure candidate availability before fallback. Does not run Godot.

Exercise seeds outside the golden fixtures, with one deterministic stream
for all activities. Check walls, branches, return and preserved spawn cells.
The optional ice shortcut has its own test in act 3.
"""
from collections import Counter
from pathlib import Path
import json
import sys

TESTS=Path(__file__).resolve().parents[1]
sys.path.insert(1,str(TESTS/'dungeon_layout_act2'))
from reference import baseline,branch,distances,DIR,specs
from oracle import FILES

SAMPLES=256


def stream():
    state=20261220
    for _ in range(SAMPLES):
        state=(1664525*state+1013904223)&0xffffffff
        yield state


def templates(index):
    code=(DIR/f'dungeon_layout_act{index+1}/{FILES[index]}.gd').read_text()
    if index:
        return json.loads(code.split('const PLAN := ')[1].split('\n\n')[0])['motifs']
    # Use the exact cell offsets of the first act; it only tries the center.
    return json.loads(code.split('const SHAPES := ')[1].split('\n\n')[0])


def forest(data,i,seed,shape):
    from reference import axes,rank
    rooms,_,cells,width,height,_,_=data
    x,y,w,h=rooms[i]
    for k in range(4):
        dx,dy=axes[(rank(seed,f'room-{i:02}')+k)%4]
        a=[x,x+w//2,x+w-1][dx+1]
        b=[y,y+h//2,y+h-1][dy+1]
        for sign in (1,-1):
            pts={(a+dx*d-dy*s*sign,b+dy*d+dx*s*sign) for d,s in shape}
            if pts & cells or any(u<=0 or v<=0 or u>=width-1 or v>=height-1 for u,v in pts):
                continue
            if {(u+r,v+t) for u,v in pts for r,t in axes}&cells=={(a,b)}:
                return pts
    return set()


def check(spec,seed,plan):
    data=baseline(spec,seed,seed%4)
    rooms,centers,floor,w,h,spawns,_=data
    count=len(floor)
    original=distances(floor,centers[0])
    assert set(original)==floor and len(set(spawns))==len(spawns)
    assert len(spawns)==(len(rooms)-2)*(2+seed%4)+1
    for i in range(1,len(rooms)-1):
        if not spec['act']:
            floor.update(forest(data,i,seed,plan))
            continue
        for k in range(len(plan)):
            motif=plan[(i+k-1)%len(plan)]
            cells=branch(data,i,seed,motif['rows'])
            if cells:
                floor.update(cells)
                break
    assert all(0<x<w-1 and 0<y<h-1 for x,y in floor)
    assert set(spawns)<=floor and centers[-1] not in spawns
    assert set(distances(floor,centers[-1]))==floor
    return 'candidate' if len(floor)>count else 'fallback'


if __name__=='__main__':
    totals=Counter()
    assert len(set(stream()))==SAMPLES
    for spec in specs:
        plan=templates(spec['act'])[spec['activityId']]
        cases=Counter()
        for seed in stream():
            result=check(spec,seed,plan)
            if result=='fallback' and not cases[result]:
                print(spec['id'],'first fallback seed',seed)
            cases[result]+=1
        totals.update(cases)
        print(spec['id'],dict(cases))
    assert sum(totals.values())==15*SAMPLES
    print('additional projections',dict(totals))
