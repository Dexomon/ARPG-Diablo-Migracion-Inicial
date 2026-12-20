import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'dungeon_layout_act2'))
from reference import axes,bounds,distances,run


def chamber(data,stats):
    rooms,centers,cells,_,_,spawns,_=data
    floor=bounds(rooms[-1])
    x,y=spawns[-1]
    assert {(x+a,y+b) for a in range(-1,2) for b in range(-1,2)}<=floor<=cells
    outside_floor=cells-floor
    gates={(u+dx,v+dy) for u,v in floor for dx,dy in axes if (u+dx,v+dy) in outside_floor}
    assert gates
    stats['external entries']+=len(gates)
    start=centers[0]
    via=[start]
    for target in (spawns[-1],centers[-1]):
        cost=distances(cells,target)
        while via[-1]!=target:
            u,v=via[-1]
            via.append(next((u+dx,v+dy) for dx,dy in axes
                            if cost.get((u+dx,v+dy))==cost[u,v]-1))
    assert via[0]==start and via[-1]==centers[-1]
    assert set(via[via.index(spawns[-1]):])<=floor
    outside=next(p for p in reversed(via) if p not in floor)
    assert outside in gates
    back=via[::-1]
    for (a,b),(c,d) in zip(back,back[1:]):
        assert (a-c,b-d) in axes and (c,d) in cells


run(5,'abyss',chamber)
