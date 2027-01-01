extends RefCounted
## Pure gates. RegionSceneBridge still confirms profile, faction, tile and reward ID.
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const INITIAL_SECONDS := [0.0, 2.0, 4.0]
const TICK_EPSILON := 1e-9

static func eligible(owner: String, creature: String) -> bool:
	if owner.is_empty() or owner.begins_with("summon/"): return false
	if creature.get_slice_count("-")!=2: return false
	var family := creature.get_slice("-",1)
	if family not in ["cultist","mage","ghost"]: return false
	var act := Regions.PALETTES.find(creature.get_slice("-",0))
	if act<0: return false
	if family not in Creatures.FIELD_ROSTERS[act] and family not in Creatures.CAVE_ROSTER and family not in Creatures.HOUSE_ROSTER:
		return false
	return family=="cultist" or posmod(owner.hash(),10)<3

static func valid_owner(zone: String, owner: String) -> bool:
	if owner.strip_edges().is_empty() or owner.begins_with("summon/"):
		return false
	# Native owners carry their zone, including /roam/ members. Opaque IDs
	# supplied by adapters are scoped by the ledger, never shared across zones.
	return not owner.begins_with("spawn/") or (owner.get_slice_count("/")>=3 and owner.get_slice("/",1)==zone and not owner.get_slice("/",2).is_empty())

static func countdown(left: float, delta: float) -> float:
	# Repeated 0.20 s ticks must not postpone a 2 s slot until the 11th tick.
	var remaining := left-delta
	return 0.0 if remaining<=TICK_EPSILON else remaining
