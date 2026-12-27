"""Independent traversal and consumer wiring. No simulation of live rewards."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json
from c105_forest import ID, WORLD, ROOT, load_reference

scripts = ROOT/'scripts'
arena = (scripts/'arena.gd').read_text()
entry = arena.split('func start_dungeon(')[1].split('func _snap_camera')[0]
assert 'forest: bool = false' in entry and '_refuge_act == 0' in arena
assert 'activity_id != "crypt" or not _forest_available()' in entry
assert entry.index('candidate.open_visit') < entry.index('save_character()') < entry.index('_dispose_world()')
assert entry.count('_spawn(')==entry.count('RewardIssuer.new(')==1
assert 'prepared.profiles[spawn.id],spawn.id' in entry and 'dungeon_minimap.configure(dungeon_layout)' in entry
assert 'enemy.path_provider = dungeon_view.next_waypoint' in arena
assert arena.count('dungeon_run.record_defeat(')==1 and arena.count('dungeon_run.complete()')==1
assert '"--no-forest-crypt"' in arena
panel = (scripts/'integration_c/c106_panel.gd').read_text()
assert 'forest.set_pressed_no_signal(false)' in panel and '_pending = ""' in panel
view = (scripts/'integration_c/c106_crypt.gd').read_text()
assert 'super._ready()' in view and 'PhysicsBody' not in view and 'CollisionShape' not in view
assert 'RewardIssuer' not in view+panel and 'record_defeat' not in view+panel

with TemporaryDirectory() as tmp:
    ref = load_reference(Path(tmp))
    spec = next(s for s in ref.specs if s['id']==ID)
    shape = json.JSONDecoder().raw_decode((WORLD/'dungeon_layout_act1/forest.gd').read_text().split('const SHAPES := ')[1])[0]['crypt']
    steps = niches = 0
    for seed in [0,1,2,3,4,5,6,7,713,4294967295]:
        data = ref.baseline(spec,seed,seed%4)
        rooms,centres,floor,w,h,spawns,_ = data
        for i in range(1,len(rooms)-1):
            extra = ref.forest(data,i,seed,shape)
            if not extra:
                continue
            floor.update(extra)
            mouth = next(q for q in floor-extra if any((q[0]+a,q[1]+b) in extra for a,b in ((1,0),(-1,0),(0,1),(0,-1))))
            tip = max(extra,key=ref.distances(floor,mouth).__getitem__)
            assert tip not in spawns and any((tip[0]+a,tip[1]+b) not in floor for a,b in ((1,0),(-1,0),(0,1),(0,-1)))
            niches += 1
        for first,second in zip([centres[0],*spawns,centres[-1]],[*spawns,centres[-1],centres[0]]):
            path = ref.distances(floor,second)
            assert first in path
            steps += path[first]
        # Replay with the same seed, including all wall runs used by the view.
        replay = ref.baseline(spec,seed,seed%4)
        for i in range(1,len(rooms)-1):
            replay[2].update(ref.forest(replay,i,seed,shape))
        assert replay==data
        for x,y in floor:
            assert (int(((x+.5-w*.5)*3)/3+w*.5),int(((y+.5-h*.5)*3)/3+h*.5))==(x,y)
    print('106C: 10 deterministic visits,',steps,'cell steps,',niches,'wall niches. Static wiring OK.')
