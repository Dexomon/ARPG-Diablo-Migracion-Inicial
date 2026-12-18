extends SceneTree
const B = preload("res://scripts/world_v2/regional_event_rotation/rotation.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_event_rotation")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var cases := 0
	var changes := 0
	for zone in B.Placement.World.list_regions():
		var pool := []
		for kind in B.Placement.KINDS:
			for i in 3:
				pool.append({"eventId":"event/%s/%s/%d"%[zone.id,kind,i],"eventKind":kind,"memberCount":B.LIMITS[kind][0]+i%(1+B.LIMITS[kind][1]-B.LIMITS[kind][0])})
		if not B.select(zone.id,0,0,pool+pool,[],30).is_empty(): return false
		for seed in 100:
			var cap := seed%38
			var result := B.select(zone.id,seed,0,pool,[],cap)
			var reversed := pool.duplicate()
			reversed.reverse()
			if result.is_empty() or result!=B.select(zone.id,seed,0,reversed,[],cap): return false
			var ids := []
			var total := 0
			for req in result.requests:
				if req.eventId in ids: return false
				ids.append(req.eventId)
				total+=req.memberCount
			if total!=result.members or total>cap or (cap>=24 and result.families.size()!=4): return false
			if result!=B.select(zone.id,seed,1,pool,[],cap): changes+=1
			for req in B.select(zone.id,seed,1,pool,ids,cap).requests:
				if req.eventId in ids: return false
			cases+=1
		if zone.kind=="field":
			var m := B.Chains.Fixture.layout(zone.id,42,zone.actIndex*14+1,0)
			var placed := B.place(m,1,pool,[],24)
			if not placed.get("ok",false) or placed.events.is_empty(): return false
	print("111B cases=",cases," visitChanges=",changes)
	return cases==3500 and changes>3000
