extends RefCounted
## Test driver for a disposable A pilot. Calls actual transitions; never install in runtime.
static func select_region(scene,id:String)->bool:
	for i in range(scene._regions.size()):
		if scene._regions[i].id==id:
			scene._choice.select(i)
			scene._load_region()
			return is_instance_valid(scene._journey) and is_instance_valid(scene._view) and scene._journey.current()==id
	return false
static func travel_gate(scene,destination:String)->bool:
	if not is_instance_valid(scene._view) or not is_instance_valid(scene._actor) or not is_instance_valid(scene._journey):return false
	for gate in scene._view.projection_snapshot().layout.gates:
		if gate.toZone==destination:
			# Fixture contact positioning, as in A's existing smoke.
			scene._actor.global_position=scene._view.position_for(gate)
			return scene._travel_gate() and scene._journey.current()==destination
	return false
static func enter_dungeon(scene)->bool:
	if not is_instance_valid(scene._view) or not is_instance_valid(scene._actor):return false
	var site:Dictionary=scene._entrance_site()
	if site.is_empty():return false
	scene._actor.global_position=scene._view.position_for(site)
	return scene._enter_dungeon() and is_instance_valid(scene._dungeon)
static func return_nested(scene)->bool:
	if not is_instance_valid(scene._dungeon) or not is_instance_valid(scene._actor):return false
	var p=scene._actor
	var origin:Dictionary=scene._return_region.duplicate(true)
	p.global_position=scene._dungeon.entrance()
	return scene._return_dungeon() and scene._actor==p and p.global_position==origin.get("position") and is_instance_valid(scene._view) and scene._view.context().zoneId==origin.get("zone")
static func observe(scene)->Dictionary:
	if not is_instance_valid(scene._actor) or not is_instance_valid(scene._journey):return {}
	if is_instance_valid(scene._dungeon):
		var s:Dictionary=scene._dungeon.snapshot()
		if s.get("rewardEnabled")!=false or not s.get("remaining") is int or s.remaining<0:return {}
		var kind:String="rift" if s.get("version")=="edran-rift-1" else "dungeon"
		return {"scope":kind,"zone":scene._journey.current(),"remaining":s.remaining,"rewardEnabled":false}
	if not is_instance_valid(scene._view) or not is_instance_valid(scene._population):return {}
	var p:Dictionary=scene._population.inspection()
	if p.get("balanced")!=true or p.get("rewardEnabled")!=false:return {}
	return {"scope":"hub" if scene._journey.current().begins_with("hub/") else "region","zone":scene._journey.current(),"population":p,"rewardEnabled":false}
static func tag(stage:String,before:Dictionary,after:Dictionary,report:Dictionary)->Dictionary:
	if stage.is_empty() or before.is_empty() or after.is_empty() or before.get("scope")!=after.get("scope") or before.get("zone")!=after.get("zone") or report.get("completed")!=true or not report.get("sampleCount") is int or report.sampleCount<1:return {}
	return {"stage":stage,"before":before.duplicate(true),"after":after.duplicate(true),"intervals":report.duplicate(true),"fixture":true,"fpsCertified":false}
