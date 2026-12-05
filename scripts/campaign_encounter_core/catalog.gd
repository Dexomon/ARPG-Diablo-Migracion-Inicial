extends RefCounted
const Creatures:=preload("res://scripts/encounter_core/creature_catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const Patterns:=preload("res://scripts/encounter_core/attack_patterns.gd")
# Context-specific permission for existing families, not a change to CreatureCatalog v1.
const NAMES:={"goblin":"Vigía de la zarza","wolf":"Acechador de los alisos","spider":"Tejedora de raíces","archer":"Tirador del sendero","treant":"Custodio astillado","wolfdark":"Huargo del umbral","cultist":"Celador del lindero","bat":"Vigía de la bóveda","slime":"Masa de resina","skeleton":"Guardia de los estratos","scorp":"Pinza de la veta","ghoul":"Acechador del socavón","ghost":"Eco del patio","imp":"Brasa del zaguán","wraith":"Sombra de las vigas"}
static func get_elite(zone_id:String,creature_id:String)->Dictionary:
	var region:=Regions.get_region(zone_id)
	if region.is_empty() or region.actIndex!=0 or not creature_id.begins_with("forest-"): return {}
	var family:=creature_id.trim_prefix("forest-")
	if not NAMES.has(family): return {}
	var roster:Array=Creatures.FIELD_ROSTERS[0]
	if region.kind in ["cave","mine"]: roster=Creatures.CAVE_ROSTER
	elif region.kind in ["house","basement"]: roster=Creatures.HOUSE_ROSTER
	if family not in roster or "élite" not in Creatures.FAMILIES[family][2]: return {}
	var base:=Creatures.get_creature(creature_id)
	if base.is_empty() or Patterns.get_pattern(base.patternId).is_empty(): return {}
	return {"creatureId":creature_id,"name":NAMES[family],"biome":"forest","archetype":"élite","role":base.role,"patternId":base.patternId,"modelKey":base.modelKey,"tint":base.tint,"source":"campaign-context-1"}
static func list_for_zone(zone_id:String)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for family in NAMES:
		var row:=get_elite(zone_id,"forest-"+family)
		if not row.is_empty(): result.append(row)
	return result
