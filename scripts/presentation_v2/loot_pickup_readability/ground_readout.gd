extends RefCounted
## Passive summary of actual ground pickups already selected/visible by Arena.
## V2 uses ledger receipts instead; see 127D. No scan of scene groups here.
const Receipt = preload("res://scripts/presentation_v2/v2_receipt_presentation/receipt_readout.gd")
const MAX_GROUPS := 8

static func _live(pickup: Variant, zone: Node) -> bool:
	return is_instance_valid(pickup) and pickup is Node3D and pickup.is_inside_tree() and not pickup.is_queued_for_deletion() and is_instance_valid(zone) and zone.is_ancestor_of(pickup) and pickup.has_method("available") and pickup.has_method("visuals_active") and pickup.call("available") == true

static func _row(pickup: Node3D, identity: Callable) -> Dictionary:
	var payload: Variant = pickup.get("payload")
	if not payload is Dictionary or not payload.get("id") is String or payload.id.is_empty():
		return {}
	var info: Variant = identity.call(payload) if identity.is_valid() else {}
	if not info is Dictionary:
		info = {}
	var row := {"id":payload.id,"label":str(pickup.get("display_name"))}
	if row.label.is_empty():
		row.label = "Objeto en el suelo"
	# Rarity comes from the verified LootBridge.view result, not color/name.
	if info.get("id") == payload.id and info.get("displayRarity") is String:
		row.rarity = info.displayRarity
	# Ownership is not a field in canonical LootBridge.view. An explicit host
	# label can be shown, but never derive an owner from class or item ID.
	if info.get("id") == payload.id and info.get("ownerLabel") is String and not info.ownerLabel.is_empty():
		row.ownerLabel = info.ownerLabel
	return row

static func inspect(zone: Node, pickups: Array, selected: Variant, inventory: Object, verified_view: Callable = Callable(), ledger: Dictionary = {}) -> Dictionary:
	var result := {"groups":[],"selected":{},"visibleCount":0,"overflow":0,"receipts":Receipt.from_snapshot(ledger),"bagFull":null}
	if is_instance_valid(inventory) and inventory.has_method("bag_count"):
		var count: Variant = inventory.call("bag_count")
		var cap: Variant = inventory.get("capacity")
		if count is int and cap is int and count >= 0 and cap > 0:
			result.bagFull = count>=cap
	var counts := {}
	var seen := {}
	for pickup in pickups:
		if not _live(pickup,zone) or not pickup.has_method("visuals_active") or pickup.call("visuals_active") != true:
			continue
		var row := _row(pickup,verified_view)
		if row.is_empty() or seen.has(row.id):
			continue
		seen[row.id] = true
		var rarity: String = row.get("rarity","Rareza no expuesta")
		counts[rarity] = int(counts.get(rarity,0))+1
		result.visibleCount += 1
	# A summary caps text only, never visibility or availability of pickup nodes.
	var keys := counts.keys()
	keys.sort()
	for key in keys:
		if result.groups.size() >= MAX_GROUPS:
			result.overflow += counts[key]
		else:
			result.groups.append({"rarity":key,"count":counts[key]})
	if _live(selected,zone):
		result.selected = _row(selected,verified_view)
	return result

static func caption(readout: Dictionary) -> String:
	var lines: Array[String] = []
	var selected: Dictionary = readout.get("selected",{})
	if not selected.is_empty():
		lines.append(selected.label)
		if selected.has("ownerLabel"):
			lines.append("Propietario: "+selected.ownerLabel)
	if readout.get("bagFull") == true:
		lines.append("Inventario lleno")
	for group in readout.get("groups",[]):
		lines.append("%s ×%d" % [group.rarity,group.count])
	if readout.get("overflow",0)>0:
		lines.append("Otros objetos visibles ×%d" % readout.overflow)
	var receipt: Dictionary = readout.get("receipts",{})
	if receipt.get("available",false):
		for line in receipt.lines:
			if line.begins_with("Objetos pendientes:") or line.begins_with("Por resolver:"):
				lines.append(line)
	return "\n".join(lines)

# Compact gameplay HUD: no repeated selected-item name or ledger counters.
# The interaction prompt remains the source for the E action.
static func compact_caption(readout: Dictionary) -> String:
	var count: int = readout.get("visibleCount",0)
	var selected: Dictionary = readout.get("selected",{})
	if count<=0 and selected.is_empty():return ""
	var parts: Array[String] = []
	if count>0:
		parts.append("Botín cercano: %d" % count)
		for group in readout.get("groups",[]):
			parts.append("%s ×%d" % [group.rarity,group.count])
		if readout.get("overflow",0)>0:parts.append("Otros ×%d" % readout.overflow)
	else:
		parts.append("Botín al alcance")
		if selected.has("rarity"):parts.append(selected.rarity)
	if readout.get("bagFull")==true:parts.append("Mochila llena")
	return " · ".join(parts)
