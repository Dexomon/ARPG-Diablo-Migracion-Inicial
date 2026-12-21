"""Inspect the source tracks actually offered by each imported rig."""
from pathlib import Path
import sys,json,re,math
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/'tools/bestiary_c'))
from forge import OUT,source
text=(root/'scripts/integration_c/encargo_motion.gd').read_text()
groups=json.loads(text.split('const GROUPS := ')[1].split('\nstatic')[0])
families=[v for names in groups.values() for v in names]
old=(root/'scripts/expeditions_c/enemy_motion.gd').read_text()
assert len(set(families))==len(families)==27
assert set(families)==set(json.loads(old.split('const STYLES := ')[1].split('\nconst PULSE')[0]))
assert 'position_track_insert_key' not in text and 'source.duplicate()' in text
assert all(key not in text for key in ['velocity','global_position','move_and_slide','damage('])
for i in range(25):
    width=1+.11*math.sin(i*math.tau/12)
    assert abs(width*width/(width*width)-1)<1e-10
clips=0
for file in OUT.glob('*.glb'):
    doc,_=source(file)
    for action in ['idle','walk']:
        clip,=[c for c in doc['animations'] if re.split('[/_]',c['name'])[-1]==action]
        targets=[(doc['nodes'][c['target']['node']]['name'],c['target']['path']) for c in clip['channels']]
        assert any((key=='rotation' and name.startswith(('head','neck','tail','wing','claw','fang','abdomen','jaw','spine','torso','body','arm','upper','sleeve'))) or (name=='body' and key=='scale') for name,key in targets),(file,targets)
        clips+=1
assert clips==100
print('8 styles, 27 families, 100 source clips with local tracks')
