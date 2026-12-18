extends SceneTree
const Population = preload("res://scripts/world_v2/region_population_preservation/population.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
# Fixture only. A binds its canonical survivor validator in the actual game.
func _fixture(member: Dictionary, saved: Dictionary) -> bool:
	return saved.get("ref")==member.id and saved.get("hp")==7 and saved.get("position")==Vector3(member.x,0,member.y)
func _initialize() -> void:
	var cases := 0
	for act in 5:
		var m := Adapter.Fixture.layout("f"+str(act),42,act*14+1,0)
		var p := Adapter.project(m,"")
		if not p.get("ok",false):
			quit(1)
			return
		var ids: Array=p.members.map(func(row):return row.id)
		for i in 100:
			var current: Dictionary=p.members[i]
			var live := {current.id:{"hp":7,"ref":current.id,"position":Vector3(current.x,0,current.y)}}
			var dead := [ids[i+1]]
			var pending := ids.duplicate()
			pending.erase(current.id)
			pending.erase(dead[0])
			var snapshot := Population.capture(p,live,dead,pending,_fixture)
			var result := Population.restore(p,snapshot,dead,_fixture)
			if snapshot.is_empty() or result!=snapshot:
				quit(1)
				return
			result.live[current.id].hp=0
			if not Population.restore(p,result,dead,_fixture).is_empty() or live[current.id].hp!=7:
				quit(1)
				return
			var resurrect := snapshot.duplicate(true)
			resurrect.pending.append(resurrect.dead.pop_back())
			if not Population.restore(p,resurrect,dead,_fixture).is_empty():
				quit(1)
				return
			pending[0]="foreign"
			if not Population.capture(p,live,dead,pending,_fixture).is_empty():
				quit(1)
				return
			cases+=1
	print("109B sequences=",cases," negatives=",cases*3)
	quit(0 if cases==500 else 1)
