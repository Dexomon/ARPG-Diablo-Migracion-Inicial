extends RefCounted
const Combat = preload("res://scripts/combat.gd")

static func resolve(actor: Node3D, forward: Vector3, candidates: Array, skill: Dictionary, resolver: Callable = Callable()) -> int:
	var count := 0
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
			var applied: bool = resolver.call(target) if resolver.is_valid() else target.receive_hit(skill.damage)
			if applied: count += 1
	return count
