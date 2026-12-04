extends RefCounted

# Pure rules for a prototype only, never the authority for Balance 2.0.
static func in_arc(origin: Vector3, forward: Vector3, target: Vector3, reach: float, half_angle_degrees: float) -> bool:
	var offset := target - origin
	offset.y = 0
	if offset.length_squared() > reach * reach:
		return false
	if offset.length_squared() < 0.00001:
		return true
	var heading := Vector3(forward.x, 0, forward.z).normalized()
	return heading.dot(offset.normalized()) >= cos(deg_to_rad(half_angle_degrees))

static func clear_path(actor: Node3D, target: Node3D) -> bool:
	var start := actor.global_position
	var finish := target.global_position
	start.y = 0.5
	finish.y = 0.5
	# Layer 1 exclusively contains terrain/walls.
	var query := PhysicsRayQueryParameters3D.create(start, finish, 1)
	return actor.get_world_3d().direct_space_state.intersect_ray(query).is_empty()

static func hit_targets(actor: Node3D, forward: Vector3, candidates: Array, reach: float, damage: int, resolver: Callable = Callable()) -> int:
	var count := 0
	var visited := {}
	for candidate in candidates:
		if not is_instance_valid(candidate) or candidate == actor or not candidate.health.alive():
			continue
		if visited.has(candidate.get_instance_id()): continue
		visited[candidate.get_instance_id()] = true
		if in_arc(actor.global_position, forward, candidate.global_position, reach, 65.0) and clear_path(actor, candidate):
			var applied: bool = resolver.call(candidate) if resolver.is_valid() else candidate.receive_hit(damage)
			if applied:
				count += 1
	return count
