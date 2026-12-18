extends RefCounted
const Posts = preload("res://scripts/world_v2/hub_npc_placements/districts.gd")
const Paths = Posts.Services.Secret

# A supplies actual stash and portal interaction cells if supported.
static func tour(hub: String, seed: int, services: Array, extras: Dictionary, occupied: Array) -> Dictionary:
	var plan := Posts.project(hub,seed,services)
	if plan.is_empty(): return {}
	var m := Posts.Services.Hubs.generate_hub(hub,seed)
	var targets := {"waypoint":Paths._cell(m,m.waypoint)}
	var blocked := {}
	for row in plan.contacts.values():
		targets[row.service]=Paths._cell(m,row.cell)
		var rect: Rect2i=row.area
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x): blocked[Vector2i(x,y)]=true
	for cell in occupied:
		if not cell is Vector2i or not Paths._floor(m,cell): return {}
		blocked[cell]=true
	var start := Paths._cell(m,m.entrance)
	for id in extras:
		var p: Variant=extras[id]
		if id not in ["stash","portal"] or not p is Vector2i or p==start or p in targets.values() or not Paths._floor(m,p): return {}
		targets[id]=p
	var unavailable := []
	var legs := []
	var current := start
	for id in ["herrero-equipment","joyero-gems","stash","tablon-quests","portal","waypoint"]:
		if not targets.has(id):
			unavailable.append(id)
			continue
		var path := Paths._path(m,current,targets[id],blocked)
		if path.is_empty(): return {}
		legs.append({"target":id,"path":path})
		current=targets[id]
	var back := Paths._path(m,current,start,blocked)
	if back.is_empty(): return {}
	return {"legs":legs,"unavailable":unavailable,"back":back,"runtimeEnabled":false}
