extends SceneTree
const B = preload("res://scripts/world_v2/region_revisit_stress_fixtures/revisit.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed region_revisit_stress_fixtures")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var total := 0
	for h in B.Contacts.Travel.World.list_hubs():
		var level: int=h.actIndex*14+1
		var ctx := {h.entryZone:{"level":level,"difficultyIndex":0}}
		var visit := B.Contacts.freeze(h.id,h.entryZone,42,level,[h.id,h.entryZone],ctx)
		if visit.is_empty(): return false
		var p := B.Contacts.Travel.Adapter.project(visit.maps[h.entryZone],"")
		var ids: Array=p.members.map(func(row): return row.id)
		var validate := func(member,state): return state.get("actor")==member.id and state.get("hp")==1
		for i in 200:
			var id: String=ids[i]
			var other: String=ids[i+1]
			var log := [{"zoneId":h.id,"kind":"travel","receiptId":"out","targetId":visit.edge.gateId},
				{"zoneId":h.entryZone,"kind":"defeat","receiptId":"loss","targetId":id},
				{"zoneId":h.entryZone,"kind":"travel","receiptId":"back","targetId":visit.edge.returnGateId}]
			var pending := ids.duplicate()
			pending.erase(id)
			pending.erase(other)
			var snapshot := B.Actors.capture(p,{other:{"actor":other,"hp":1}},[id],pending,validate)
			var closed: Dictionary=bytes_to_var(var_to_bytes(snapshot))
			var result := B.resume(visit,log,p,closed,validate)
			if result.get("population")!=snapshot: return false
			match i%5:
				0: closed.context.seed+=1
				1: closed.pending[0]="foreign"
				2: log[1].receiptId="out"
				3: closed.live[other].hp=0
				4: log[1].targetId=other
			if not B.resume(visit,log,p,closed,validate).is_empty() or snapshot!=result.population: return false
			total+=1
		print("checked ",h.id)
	print("125B roundtrips=",total," rejected=",total)
	return total==1000
