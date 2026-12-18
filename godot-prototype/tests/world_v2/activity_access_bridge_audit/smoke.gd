extends SceneTree
const Scene = preload("res://tools/world_v2/combat_preview.tscn")
const Audit = preload("res://scripts/world_v2/activity_access_bridge_audit/access_map.gd")
const Data = preload("res://scripts/quest_content_v2/acts_ii_v/act_content_data.gd")
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var ok := _check(scene)
	scene.free()
	await process_frame
	print("177B ok=",ok)
	quit(0 if ok else 1)

func _gate(scene,target: String) -> bool:
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone==target:
			scene._actor.global_position=scene._view.position_for(g)
			return scene._travel_gate()
	return false

func _check(scene) -> bool:
	if not is_instance_valid(scene._contracts): return false
	var ids := []
	for q in Data.DATA.quests: ids.append(q.id)
	var first := Audit.inspect(scene,ids,[],[])
	if first.is_empty() or first.rift!="hub" or first.dungeon.reason!="no_entrance": return false
	if not Audit.inspect(scene,["q","q"],[],[]).is_empty(): return false
	if not _gate(scene,"hub/act-0"): return false
	var board: Dictionary=scene._contracts.snapshot()
	var stones: int=scene._rift_stones
	var serial: int=scene._rift_serial
	var hub := Audit.inspect(scene,ids,[],[])
	if hub.rift!="quote" or hub.extreme_rift!="level" or hub.contracts.size()!=5 or hub.startAllowed: return false
	for row in board.offers:
		if hub.contracts[row.id].reason!="board" or hub.contracts[row.id].target!=row.target: return false
	for id in ids:
		if hub.campaign[id].reason not in ["region","prerequisite"]: return false
	if board!=scene._contracts.snapshot() or stones!=scene._rift_stones or serial!=scene._rift_serial: return false
	var route := Audit.Routes.World.route("hub/act-0","r0",0,0)
	if route.size()<2: return false
	for zone in route.slice(1):
		if not _gate(scene,zone): return false
	var site: Dictionary=scene._entrance_site()
	if site.is_empty(): return false
	scene._actor.global_position=scene._view.position_for(site)
	var ruins := Audit.inspect(scene,[],[],[])
	print("177B quests=",ids.size()," contracts=",hub.contracts.size()," rifts=",hub.rift,"/",hub.extreme_rift," dungeon=",ruins.dungeon)
	return ruins.dungeon.reason=="near" and ruins.dungeon.siteId==site.siteId and ruins.rift=="hub"
