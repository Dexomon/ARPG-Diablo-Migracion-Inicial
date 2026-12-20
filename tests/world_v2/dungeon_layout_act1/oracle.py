"""Independent cell-level model, not a GDScript execution."""
from collections import Counter
from itertools import product
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
DIR=ROOT/'scripts/world_v2'
shapes=json.loads((DIR/'dungeon_layout_act1/forest.gd').read_text().split('const SHAPES := ')[1].split('\n\n')[0])
specs=json.loads((DIR/'dungeon_layout_variants/layout_data.gd').read_text().split('const DATA := ')[1])
axes=[(0,-1),(1,0),(0,1),(-1,0)]


def rank(seed,label):
    code=2166136261
    for ch in f'{seed}|{label}'.encode():
        code=((code^ch)*16777619)&0xffffffff
    return code


def baseline(spec,seed):
    lo={'crypt':5,'ruins':6,'caverns':7}[spec['activityId']]
    step=lo+7
    state=seed
    def draw(a,b):
        nonlocal state
        state=(1664525*state+1013904223)&0xffffffff
        return a+((state*(b-a+1))>>32)
    rooms=[]
    centers=[]
    cells=set()
    slots=spec['slots']
    for slot in slots:
        w,h=draw(lo,lo+3),draw(lo,lo+3)
        x=1+(slot%3)*step+draw(1,step-w-1)
        y=1+(slot//3)*step+draw(1,step-h-1)
        rooms.append((x,y,w,h))
        centers.append((x+w//2,y+h//2))
        cells.update(product(range(x,x+w),range(y,y+h)))
    edges=[]
    assert spec['axisPreference']=='mixed'
    for i,a in enumerate(slots):
        for j,b in enumerate(slots[:i]):
            if abs(a%3-b%3)+abs(a//3-b//3)==1:
                edges.append((rank(seed,f"{spec['id']}/{j}/{i}"),j,i))
    groups=list(range(len(slots)))
    extra=spec['extraLinks']
    for _,i,j in sorted(edges):
        a,b=groups[i],groups[j]
        if a==b:
            if not extra:continue
            extra-=1
        else:
            groups=[a if g==b else g for g in groups]
        (x,y),(u,v)=centers[i],centers[j]
        if rank(seed,f"{spec['id']}/bend/{i}/{j}")%2:
            x,u=u,x
            y,v=v,y
        cells.update((k,y) for k in range(min(x,u),max(x,u)+1))
        cells.update((u,k) for k in range(min(y,v),max(y,v)+1))
    return rooms,centers,cells,step*3+2,step*((len(slots)+2)//3)+2


def distances(cells,start):
    queue=[start]
    result={start:0}
    for x,y in queue:
        for dx,dy in axes:
            q=x+dx,y+dy
            if q in cells and q not in result:
                result[q]=result[x,y]+1
                queue.append(q)
    return result


def candidate(data,room,i,seed,shape):
    rooms,centers,cells,width,height=data
    x,y,w,h=room
    for j in range(4):
        dx,dy=axes[(rank(seed,f'room-{i:02}')+j)%4]
        a=[x,x+w//2,x+w-1][dx+1]
        b=[y,y+h//2,y+h-1][dy+1]
        for sign in [1,-1]:
            points={(a+dx*d-dy*s*sign,b+dy*d+dx*s*sign) for d,s in shape}
            if cells & points or not all(0<u<width-1 and 0<v<height-1 for u,v in points):
                continue
            contacts={(u+r,v+t) for u,v in points for r,t in axes} & cells
            if contacts=={(a,b)}:
                assert len(points)==len(shape)
                return points
    return set()


for spec in specs:
    if spec['act']!=0:continue
    stats=Counter()
    for seed in [*range(100),1337,2026,4294967295]:
        data=baseline(spec,seed)
        rooms,centers,floor,_,_=data
        original=distances(floor,centers[0])
        assert set(original)==floor
        added=0
        for i,r in enumerate(rooms[1:-1],1):
            branch=candidate(data,r,i,seed,shapes[spec['activityId']])
            added+=bool(branch)
            floor.update(branch)
        changed=distances(floor,centers[0])
        assert set(changed)==floor and all(changed[p]==d for p,d in original.items())
        stats[added]+=1
    assert not stats[0],stats
    print(spec['id'],sum(stats.values()),'seeds, branches per map',dict(sorted(stats.items())))
