extends RefCounted
## One swept step. Combat, visual lifetime and hit feedback stay with the caller.
## Exclude by body RID across the entire flight, not by shape within a step.
static func sweep(space: PhysicsDirectSpaceState3D, start: Vector3, finish: Vector3,
		piercing: bool, excluded: Array[RID]) -> Array[Dictionary]:
	var contacts: Array[Dictionary] = []
	if start == finish:
		return contacts
	var ray := PhysicsRayQueryParameters3D.create(start, finish, 1 | 4)
	ray.hit_from_inside = true
	while true:
		ray.exclude = excluded
		var hit := space.intersect_ray(ray)
		if hit.is_empty():
			break
		var body: RID = hit.rid
		if body in excluded:
			break
		contacts.append(hit)
		var actor: Node3D = hit.collider as Node3D
		if not piercing or not is_instance_valid(actor) or not actor.is_in_group("enemies") or not actor.health.alive():
			break
		excluded.append(body)
	return contacts
