"""Independent arithmetic model and static checks, not a Godot run."""
from pathlib import Path
from itertools import combinations
import re

src=Path(__file__).resolve().parents[2]/'scripts'
wear=(src/'integration_c/encargo_durability.gd').read_text()
arena=(src/'arena.gd').read_text()
limit,cost=[int(re.search(rf'const {key} := (\d+)',wear)[1]) for key in ('LIMIT','COST')]
assert 0<cost<=limit and limit%cost==0
checks=0
for n in range(1,7):
    for equipped in combinations(range(6),n):
        cards=[limit]*6
        for step in range(limit//cost):
            quote={i:cards[i]-cost for i in equipped}
            assert min(quote.values())>=0
            for i in equipped:cards[i]=quote[i]
            assert all(cards[i]==limit-(step+1)*cost if i in equipped else cards[i]==limit for i in range(6))
            checks+=1
        assert any(cards[i]<cost for i in equipped)
flow=arena.split('func _choose_revive(')[1].split('\nfunc ')[0]
assert flow.count('condition_book.pay(')==1
assert flow.index('condition_book.pay(')<flow.index('reset_expedition(_defeat_slot)')
assert 'player.health.alive()' in flow and '_defeat_run!=_run_id' in flow
assert 'condition_book.repair' in arena and 'inventory.details_for(item)' in (src/'items/inventory_panel.gd').read_text()
assert 'profile_' not in wear and 'DirAccess.rename_absolute' in wear
assert 'revivir' in (src/'hud.gd').read_text().lower()
print(checks,'wear steps in 63 equipment combinations, integration links checked')
