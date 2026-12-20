"""Geometry reference for candidate layouts. Does not execute GDScript."""
from collections import Counter
from itertools import product
import json
import sys
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
DIR=ROOT/'scripts/world_v2'
specs=json.loads((DIR/'dungeon_layout_variants/layout_data.gd').read_text().split('const DATA := ')[1])
axes=[(0,-1),(1,0),(0,1),(-1,0)]


def rank(seed,label):
    code=2166136261
    for ch in f'{seed}|{label}'.encode():
        code=((code^ch)*16777619)&0xffffffff
    return code


def baseline(spec,seed,difficulty):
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
    links=[]
    for i,a in enumerate(slots):
        for j,b in enumerate(slots[:i]):
            if abs(a%3-b%3)+abs(a//3-b//3)==1:
                direction='horizontal' if a//3==b//3 else 'vertical'
                edges.append((direction!=spec['axisPreference'],rank(seed,f"{spec['id']}/{j}/{i}"),j,i))
    groups=list(range(len(slots)))
    extra=spec['extraLinks']
    for _,_,i,j in sorted(edges):
        a,b=groups[i],groups[j]
        if a==b:
            if not extra:continue
            extra-=1
        else:
            groups=[a if g==b else g for g in groups]
        links.append((i,j))
        (x,y),(u,v)=centers[i],centers[j]
        if rank(seed,f"{spec['id']}/bend/{i}/{j}")%2:
            x,u=u,x
            y,v=v,y
        cells.update((k,y) for k in range(min(x,u),max(x,u)+1))
        cells.update((u,k) for k in range(min(y,v),max(y,v)+1))
    # Advance over the original bends, then reproduce V1 placement inside
    # the relocated rooms, including the guard and the reserved exit cell.
    for _ in rooms[1:]:
        draw(0,1)
    spawns=[]
    for i,(x,y,w,h) in enumerate(rooms[1:],1):
        space=[(u,v) for v in range(y+1,y+h-1) for u in range(x+1,x+w-1)]
        if i==len(rooms)-1:
            space.remove(centers[-1])
            spawns.append(space[draw(0,len(space)-1)])
            break
        for _ in range(2+difficulty):
            spawns.append(space.pop(draw(0,len(space)-1)))
            draw(0,1)  # one advance per archetype, value unused
    return rooms,centers,cells,step*3+2,step*((len(slots)+2)//3)+2,spawns,sorted(links)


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


def bounds(r):
    x,y,w,h=r
    return set(product(range(x,x+w),range(y,y+h)))


def branch(data,i,seed,rows):
    rooms,centers,cells,width,height,_,_=data
    x,y,w,h=rooms[i]
    shape=[(d+1,c-len(row)//2) for d,row in enumerate(rows) for c,ch in enumerate(row) if ch=='#']
    assert len(distances(set(shape),shape[0]))==len(shape)
    region=bounds(rooms[i])
    for j in range(4):
        dx,dy=axes[(rank(seed,f'room-{i:02}')+j)%4]
        a=[x,x+w//2,x+w-1][dx+1]
        b=[y,y+h//2,y+h-1][dy+1]
        for shift,sign in product([0,-1,1],[1,-1]):
            floor={(a+dx*d-dy*(c*sign+shift),b+dy*d+dx*(c*sign+shift)) for d,c in shape}
            if cells & floor or not all(0<u<width-1 and 0<v<height-1 for u,v in floor):
                continue
            mouths={(a-dy*(c*sign+shift),b+dx*(c*sign+shift)) for d,c in shape if d==1}
            if not mouths or not mouths<=region:continue
            contacts=[(u+r,v+t) for u,v in floor for r,t in axes if (u+r,v+t) in cells]
            if set(contacts)==mouths and len(contacts)==len(mouths):
                return floor
    return set()


def checksum(cells,w,h):
    # Dense tiles in the same order as layout.tiles; zero means walkable.
    h32=2166136261
    for y in range(h):
        for x in range(w):
            h32=((h32^int((x,y) not in cells))*16777619)&0xffffffff
    return h32


def run(act,stem,extra=None):
    src=(DIR/f'dungeon_layout_act{act}/{stem}.gd').read_text()
    plan=json.loads(src.split('const PLAN := ')[1].split('\n\n')[0])
    assert plan['act']==act-1
    cases=0
    examples=[]
    seen=set()
    for spec in specs:
        if spec['act']!=plan['act']:continue
        motifs=plan['motifs'][spec['activityId']]
        stats=Counter()
        for seed in [*range(100),1337,2026,4294967295]:
            difficulty=seed%4
            data=baseline(spec,seed,difficulty)
            rooms,centers,cells,w,h,spawns,_=data
            original=distances(cells,centers[0])
            assert set(original)==cells and len(set(spawns))==len(spawns)
            assert set(spawns)<=cells and not set(spawns)&set((centers[0],centers[-1]))
            assert spawns[-1] in bounds(rooms[-1])
            additions=0
            for i in range(1,len(rooms)-1):
                for j in range(len(motifs)):
                    motif=motifs[(i-1+j)%len(motifs)]
                    points=branch(data,i,seed,motif['rows'])
                    if points:
                        cells.update(points)
                        stats[motif['name']]+=1
                        additions+=1
                        break
            assert additions,(spec,seed)
            changed=distances(cells,centers[0])
            assert set(changed)==cells and all(changed[p]==d for p,d in original.items())
            if extra:
                extra(data,stats)
            assert set(distances(cells,centers[-1]))==cells
            assert set(spawns)<=cells and original.keys()<=cells
            cases+=1
            if seed in [0,42,1337,2026,4294967295]:
                examples.append([spec['id'],seed,difficulty,len(cells),checksum(cells,w,h),*spawns[-1]])
            seen.add(spec['id'])
        for motif in motifs:
            assert stats[motif['name']]>0
        print(spec['id'],dict(stats))
    assert cases==309 and len(seen)==3
    print(cases,'layouts, complete reachability and return')
    target=Path(__file__).resolve().parent.parent/f'dungeon_layout_act{act}/cases.gd'
    source='extends RefCounted\n## id, seed, difficulty, floor count, FNV32, guardian X/Y\nconst CASES := [\n'
    source+=',\n'.join('\t'+json.dumps(r) for r in examples)+'\n]\n'
    if sys.argv[1:]==['--write']:
        target.write_text(source)
    assert target.read_text()==source,'verify the changes before regenerating with --write'
