extends RefCounted
const Combat = preload("res://scripts/combat.gd")

static func resolve(actor: Node3D, forward: Vector3, candidates: Array, skill: Dictionary, resolver: Callable = Callable(), preferred_id: int = 0) -> int:
	var count := 0
	var closest: Node3D = null
	var closest_distance := INF
	var closest_id := 0
	var visited := {}
	for target in candidates:
		if not is_instance_valid(target) or target == actor or not target.health.alive():
			continue
		var id: int = target.get_instance_id()
		if visited.has(id):
			continue
		visited[id] = true
		var offset: Vector3 = target.global_position - actor.global_position
		offset.y = 0
		var inside := offset.length_squared() <= float(skill.reach) ** 2 if skill.shape == "circle" else Combat.in_arc(actor.global_position, forward, target.global_position, skill.reach, 65.0)
		if inside and Combat.clear_path(actor, target):
			if skill.shape == "single":
				var distance := offset.length_squared()
				if closest == null or (id == preferred_id and closest_id != preferred_id) or (closest_id != preferred_id and (distance < closest_distance or (distance == closest_distance and id < closest_id))):
					closest = target
					closest_distance = distance
					closest_id = id
				continue
			var applied: bool = resolver.call(target) if resolver.is_valid() else target.receive_hit(skill.damage)
			if applied: count += 1
	if closest != null:
		return 1 if (resolver.call(closest) if resolver.is_valid() else closest.receive_hit(skill.damage)) else 0
	return count
