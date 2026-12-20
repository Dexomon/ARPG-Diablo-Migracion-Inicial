import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'dungeon_layout_act2'))
from reference import run

from reference import axes, distances, bounds


def shortcut(data,stats):
    rooms,centers,floor,_,_,_,links=data
    for i,j in links:
        if not i or j==len(rooms)-1:continue
        first,second=rooms[i],rooms[j]
        u,v,w,h=first
        x,y,a,b=second
        if u+w<=x or x+a<=u:
            ends=[((min(u+w,x+a)-1,k),(max(u,x),k)) for k in range(max(v,y),min(v+h,y+b))]
        else:
            ends=[((k,min(v+h,y+b)-1),(k,max(v,y))) for k in range(max(u,x),min(u+w,x+a))]
        for p,q in ends:
            start,end=p[0]+p[1],q[0]+q[1]
            delta=(int(q[0]>p[0]),int(q[1]>p[1]))
            cells={(p[0]+delta[0]*k,p[1]+delta[1]*k) for k in range(1,end-start)}
            if not cells or cells & floor:continue
            contacts={(a+dx,b+dy) for a,b in cells for dx,dy in axes} & floor
            if contacts!={p,q}:continue
            before=distances(floor,p)[q]
            if before<=len(cells)+1:continue
            floor.update(cells)
            assert {p,q}<=bounds(first)|bounds(second)
            assert distances(floor,p)[q]==len(cells)+1
            assert not cells & (bounds(rooms[0])|bounds(rooms[-1]))
            stats['shortcuts']+=1
            stats['saved at mouths']+=before-len(cells)-1
            return
    stats['without shortcut']+=1


run(3,'ice',shortcut)
