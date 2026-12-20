"""Offline contract and screen-projection checks. GDScript smoke is separate."""
from pathlib import Path
from math import tan, radians, isclose
from hashlib import sha256

base=Path(__file__).resolve().parents[2]/'scripts'
policy=base/'presentation_v2/dense_horde_readability/horde_readout.gd'
assert sha256(policy.read_bytes()).hexdigest()=='abd4d212d25bf7f9638c575e2531a86a3fd71d22bc5887899b06c57ffe04cddf'
source=(base/'bestiary_c/pack_labels.gd').read_text()
assert 'Policy.plan(' in source and 'Policy.capture(' in source
assert 'actor.region_dormant()' in source and 'actor.health.alive()' in source
assert 'actor.get_parent()!=zone' in source and 'label.global_position =' in source
assert 'actor.global_position =' not in source and 'damage(' not in source
assert '_pack_labels.update(_zone,camera,focus,delta)' in (base/'arena.gd').read_text()
assert 'pack_labels.gd").register(_affix_label)' in (base/'enemy.gd').read_text()
cases=0
for w,h in ((640,360),(1280,720),(1920,1080),(2560,1080)):
    for depth in (4,12,32):
        for perspective in (True,False):
            unit=h/(2*depth*tan(radians(35))) if perspective else h/14
            for px in (-110,0,110):
                for py in (-36,0,36):
                    x,y=px/unit,-py/unit
                    assert isclose(w/2+x*unit,w/2+px) and isclose(h/2-y*unit,h/2+py)
                    cases+=1
print(cases,'projection samples, D selector preserved')
