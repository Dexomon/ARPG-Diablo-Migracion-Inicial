extends RefCounted
## One owner per Arena. Never retain a scene, physics object or profile.
const Enemy = preload("res://scripts/enemy.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var _survivors := {}
var _ground := {}

# zone_id is the outgoing layout. The travel authority may already be in the next zone.
func leave(zone_id: String, view: Node3D) -> void:
	var live: Dictionary = _survivors.get(zone_id,{})
	var loot: Array = []
	for node in view.get_children():
		if node.is_queued_for_deletion(): continue
		if node is Enemy and node.has_meta("region_spawn_id"):
			var id: String = node.get_meta("region_spawn_id")
			if node.health.alive():
				live[id] = node.v2_survivor_state()
			else:
				live.erase(id)
		elif node is Pickup and node.available() and not node.payload.is_empty():
			loot.append({"payload":node.payload.duplicate(true),"position":node.position,
				"label":node.display_name,"art":node.art_identity.duplicate(true)})
	_survivors[zone_id] = live
	_ground[zone_id] = loot

func position_for(zone_id: String, id: String, fallback: Vector3) -> Vector3:
	return _survivors.get(zone_id,{}).get(id,{}).get("position",fallback)

func restore_actor(zone_id: String, id: String, actor: Enemy) -> void:
	var live: Dictionary = _survivors.get(zone_id,{})
	if not live.has(id): return
	var row: Dictionary = live[id]
	live.erase(id)
	if not actor.restore_v2_survivor(row):
		push_warning("Estado regional incompatible · "+id)

func forget(zone_id: String, id: String) -> void:
	if _survivors.has(zone_id): _survivors[zone_id].erase(id)

func restore_ground(zone_id: String, view: Node3D, origin: Vector3) -> void:
	var rows: Array = _ground.get(zone_id,[])
	_ground.erase(zone_id)
	for row in rows:
		var pickup := Pickup.new()
		pickup.position = row.position
		pickup.payload = row.payload
		pickup.display_name = row.label
		pickup.art_identity = row.art
		pickup.initial_visuals = view.to_global(row.position).distance_to(origin)<=Pickup.SHOW_RADIUS
		view.add_child(pickup)

# Completed proofs belong to the journal. Unclaimed slots pin an old procedural
# seed and are only meaningful for the life of the current world.
static func claimed(bindings: Array) -> Array:
	return bindings.filter(func(b): return not b.receiptId.is_empty())

static func journal_only(profile: Dictionary) -> void:
	var journal: Dictionary = profile.get("campaign",{})
	if not journal.has("eliteBindings"): return
	var done := claimed(journal.eliteBindings)
	if done.is_empty():
		journal.erase("eliteBindings")
	else:
		journal.eliteBindings = done
