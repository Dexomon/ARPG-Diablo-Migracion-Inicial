"""Independent walkability of the five settlement plans, at 0.5 m resolution."""
import json,math
from pathlib import Path
root=Path(__file__).resolve().parents[2]
source=(root/'scripts/integration_c/encargo_villages.gd').read_text()
plans=json.loads(source.split('const PLACES := ')[1].split('\nconst EXIT')[0])
assert list(plans)==['f0','f1','f2','f3','f4']
assert all(len(set(row[k] for row in plans.values()))==5 for k in (0,1,2,3,4,5))
names=set()
for act,plan in enumerate(plans.values()):
    px,pz=plan[6]
    blocks=[(px,pz,1.,0.,1.35,1.35)]
    doors=[]
    def open_at(p):
        x,z=p
        for a,b,s,c,w,d in blocks:
            if abs((x-a)*s+(z-b)*c)<d+.4 and abs((x-a)*c-(z-b)*s)<w+.4:
                return False
        return True
    for i,(x,z) in enumerate(plan[8]+[plan[7]]):
        church=i==len(plan[8])
        d=3 if church else 2
        w=3 if church else 2.2+(i+1)%3*.21
        r=math.hypot(px-x,pz-z)
        dx,dz=(px-x)/r,(pz-z)/r
        blocks.append((x,z,dx,dz,w,d))
        doors.append((x+(d+1)*dx,z+(d+1)*dz))
    queue=[(0,16)]
    seen=set(queue)
    for x,z in queue:
        for u,v in [(x-.5,z),(x+.5,z),(x,z-.5),(x,z+.5)]:
            if max(abs(u),abs(v))<=20.5 and (u,v) not in seen and open_at((u,v)):
                seen.add((u,v))
                queue.append((u,v))
    for i in range(3):
        a=math.tau*i/3+act*.47
        doors.append((px+3.42*math.sin(a),pz+3.42*math.cos(a)))
    assert len(plan[9])==3
    names.update(row[0] for row in plan[9])
    for goal in doors+[(0,19)]:
        assert min(math.dist(goal,p) for p in seen)<.5,(plan[0],goal)
    print(plan[0],len(plan[8]),'homes, church and plaza reachable;',len(seen),'samples')
assert len(names)==15
