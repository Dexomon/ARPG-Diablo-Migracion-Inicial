"""Independent expected progress matrix and static guard order. No runtime claim."""
from collections import Counter
import json
from pathlib import Path

scripts = Path(__file__).resolve().parents[2]/'scripts'
def data(path,key):
    return json.JSONDecoder().raw_decode((scripts/path).read_text().split('const '+key+' := ')[1])[0]

stories=data('world_v2/dungeon_objective_pool/objectives.gd','STORIES')
rows=data('world_v2/dungeon_layout_variants_layout_data.gd','DATA')
counts=Counter()
for row in rows:
    kind=stories[row['id']][0]
    counts[kind]+=1
    if kind=='relic':
        continue
    last=len(row['slots'])-1
    for d in range(4):
        ids=[f'spawn-{r:02}-{i:02}' for r in range(1,last) for i in range(2+d)]
        boss=f'boss-{last:02}'
        required=set(ids+[boss])
        targets={boss} if kind=='guardian' else required
        for order in ([boss]+ids,ids+[boss]):
            pending=required.copy()
            for i,receipt in enumerate(order):
                assert receipt in pending
                pending.remove(receipt)
                progress=len(targets-pending)
                assert progress==(int(boss not in pending) if kind=='guardian' else i+1)
                assert bool(pending)==(i+1<len(order))
            assert progress==len(targets) and not pending
            counts['sequences']+=1
assert counts=={'guardian':5,'clear':5,'relic':5,'sequences':80}
arena=(scripts/'arena.gd').read_text()
body=arena.split('func _record_enemy_defeat(')[1]
assert body.index('_dungeon_goal.accepts') < body.index('dungeon_run.record_defeat') < body.index('_dungeon_goal.observe')
assert '_dungeon_goal = null' in arena.split('func _return_to_arena()')[1].split('func _start_region')[0]
assert 'hud.set_quest(_dungeon_goal.headline,_dungeon_goal.guidance)' in arena
goal=(scripts/'integration_c/c108_objective.gd').read_text()
for guard in ['get_ref() == enemy','enemy.health.alive()','Registry._matches','dungeon_run_id','_count+1','Pool.progress','_actors.erase(id)']:
    assert guard in goal
for forbidden in ['.record_defeat(','.complete(','reward_issuer','wallet','grant(']:
    assert forbidden not in goal
print('108C expected sequences and guard order:',dict(counts))
