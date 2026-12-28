extends RefCounted
## Read after a physics step. Never drives actors or writes to their transforms.
const FLOOR_Y := .002
var samples := 0
var telegraph_samples := 0
var wall_contacts := 0
var peer_contacts := 0
var max_body_error := 0.0
var max_lift := 0.0
var max_vertical_speed := 0.0

# Intersect the swept centre in XZ against the interior of a solid.
# A tangent along the outer face is legal. Check both directions.
static func crosses(a: Vector3, b: Vector3, solid: Rect2) -> bool:
	var lo := 0.0
	var hi := 1.0
	var origin := Vector2(a.x, a.z)
	var step := Vector2(b.x, b.z) - origin
	for axis in 2:
		var x := origin[axis]
		var left := solid.position[axis]
		var right := solid.end[axis]
		if absf(step[axis]) < .000001:
			if x <= left or x >= right:
				return false
		else:
			var t0 := (left - x) / step[axis]
			var t1 := (right - x) / step[axis]
			lo = maxf(lo, minf(t0, t1))
			hi = minf(hi, maxf(t0, t1))
			if hi <= lo:
				return false
	return true

func observe(actor: CharacterBody3D, lift: float, warning_visible: bool) -> void:
	samples += 1
	telegraph_samples += int(warning_visible)
	max_body_error = maxf(max_body_error, absf(actor.global_position.y - FLOOR_Y))
	max_lift = maxf(max_lift, absf(lift))
	max_vertical_speed = maxf(max_vertical_speed, absf(actor.velocity.y))
	for i in actor.get_slide_collision_count():
		var slide := actor.get_slide_collision(i)
		for j in slide.get_collision_count():
			var other := slide.get_collider(j)
			if other is StaticBody3D:
				wall_contacts += 1
			elif other is CharacterBody3D and other.is_in_group("enemies"):
				peer_contacts += 1

func report() -> Dictionary:
	return {"samples": samples, "telegraphSamples": telegraph_samples,
		"staticContacts": wall_contacts, "peerContacts": peer_contacts,
		"maxBodyError": max_body_error, "maxLift": max_lift, "maxVy": max_vertical_speed}
