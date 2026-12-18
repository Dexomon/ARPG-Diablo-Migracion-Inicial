extends RefCounted
const Rescue = preload("res://scripts/world_v2/regional_rescue_events/rescue.gd")
const POSTS := ["Vado del oeste","Salinas altas","Aguja de nieve","Compuerta sur","Arco de vigilia"]

# Select references from one approved group, never instantiate another wave.
static func project(m: Dictionary, sites: Array, visit: String, allowed: Array) -> Dictionary:
	var task := Rescue.base(m,"defend","site/"+m.zoneId+"/enclave",sites,visit)
	if task.is_empty() or "site/"+m.zoneId+"/camp" not in sites: return {}
	var target: int=task.phases[1].targetCount
	var closest := INF
	var selected := []
	for pack in m.packs:
		var roster := []
		var score := 0.0
		for member in pack.members:
			if member.id not in allowed or member.id in roster or member.archetype!="normal": continue
			roster.append(member.id)
			score+=Vector2i(member.x,member.y).distance_squared_to(task.anchor)
			if roster.size()==target: break
		if roster.size()==target and score<closest:
			closest=score
			selected=roster
	if selected.is_empty(): return {}
	task["post"]=POSTS[task.act]
	task["waves"]=[selected.slice(0,2),selected.slice(2)]
	return task
