extends SceneTree
const B = preload("res://scripts/world_v2/faction_reputation_objectives/commissions.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed faction_reputation_objectives")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var ids := {}
	for act in 5:
		var c := B.catalog(act)
		if c.is_empty(): return false
		var access: Array=c.orders.map(func(r): return r.objective)
		var rank := {c.reference:0}
		if B.project(act,rank,access,[c.npcRef]).orders.size()!=1: return false
		if not B.project(act,rank,access,[]).is_empty() or not B.project(act,{},access,[c.npcRef]).is_empty(): return false
		rank[c.reference]=1
		var result := B.project(act,rank,access,[c.npcRef])
		if result.orders.size()!=2 or rank[c.reference]!=1: return false
		for order in result.orders:
			if ids.has(order.id) or order.choices[0].id==order.choices[1].id: return false
			ids[order.id]=true
	print("115B circles=5 orders=",ids.size())
	return ids.size()==10
