extends RefCounted
## Evaluate the threshold, never grant travel. The regional guardian is
## evidence from the campaign, not the boss of the destination dungeon.
const Crypt = preload("res://scripts/world_v2/sealed_crypts/sealed_crypts.gd")
const Discovery = preload("res://scripts/world_v2/secret_discovery_evidence/discovery.gd")
const Registry = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const VERSION := "edran-crypt-threshold-1"
const GATES := ["characterId","visitId","mapId","accessibleZones","discoveredSiteIds","entryEligible","guardian"]
const GUARDIAN := ["characterId","zoneId","creatureId","receiptId","defeated"]
# These lines are only offered after a confirmed inspection.
const INSCRIPTIONS := {
	"sealed-crypt/0":["Una raíz trenza los dientes de la cerradura.","La raíz se afloja. En la piedra queda la marca de una corona."],
	"sealed-crypt/1":["Ocho hilos de ceniza atraviesan la junta del portón.","Los hilos se deshacen al soplar. La ceniza dibuja una escalera."],
	"sealed-crypt/2":["La escarcha cubre una mano tallada en el umbral.","El hielo cede bajo tu palma. La roca conserva un calor tenue."],
	"sealed-crypt/3":["El cerrojo proyecta una sombra sin que haya luz.","La sombra se recoge dentro de la piedra. Se oye girar un contrapeso."],
	"sealed-crypt/4":["Hay cinco hendiduras de garra en el cristal oscuro.","Una vibración recorre las marcas y el cristal devuelve tu reflejo."]
}

static func _status(state: String, message: String = "") -> Dictionary:
	return {"version":VERSION,"state":state,"text":message,"requirementsMet":state=="review",
		"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}

static func _identities(values: Variant, zones: bool) -> bool:
	if typeof(values)!=TYPE_ARRAY or values.is_empty() or values.size()>35:
		return false
	var seen := {}
	for key in values:
		if not Rules.ascii_id(key,96) or seen.has(key):
			return false
		if zones:
			if Crypt.World.get_region(key).is_empty():
				return false
		else:
			var site := Crypt.Secret.Sites.get_site(key)
			if site.is_empty() or site.get("kind")!="secret":
				return false
		seen[key] = true
	return true

static func _eligible(row: Dictionary, ctx: Dictionary, facts: Dictionary, visit: Dictionary, inspection: Dictionary) -> bool:
	if not Rules.shape(facts,GATES) or typeof(facts.entryEligible)!=TYPE_BOOL or not facts.entryEligible:
		return false
	for key in ["characterId","visitId","mapId"]:
		if typeof(facts[key])!=TYPE_STRING or facts[key]!=ctx[key]:
			return false
	if not _identities(facts.accessibleZones,true) or not _identities(facts.discoveredSiteIds,false):
		return false
	var g: Variant = facts.guardian
	if not Rules.shape(g,GUARDIAN) or typeof(g.defeated)!=TYPE_BOOL or not g.defeated:
		return false
	if not Rules.ascii_id(g.receiptId,96) or g.receiptId in [inspection.receiptId,visit.receiptId]:
		return false
	return g.characterId==ctx.characterId and g.creatureId==row.guardianId and g.zoneId==row.guardianZone \
		and row.zoneId in facts.accessibleZones and row.guardianZone in facts.accessibleZones \
		and row.siteId in facts.discoveredSiteIds and ctx.level>=row.minLevel

static func _reciprocal(path: Array, back: Array) -> bool:
	if path.size()<2 or path.size()!=back.size():
		return false
	for i in path.size():
		if path[i]!=back[path.size()-1-i]:
			return false
		if i>0 and absi(path[i].x-path[i-1].x)+absi(path[i].y-path[i-1].y)!=1:
			return false
	return true

static func assess(m: Dictionary, ctx: Dictionary, visit: Dictionary, inspection: Dictionary,
		facts: Dictionary, reserved: Array = []) -> Dictionary:
	var proof := Discovery.regional(m,ctx,visit,inspection)
	if proof.is_empty():
		return _status("unknown")
	var row: Dictionary = {}
	for spec in Crypt.Data.DATA:
		if spec.siteId==proof.targetId and spec.zoneId==proof.locationId:
			row = spec
			break
	if row.is_empty() or not INSCRIPTIONS.has(row.id):
		return _status("unknown")
	var lines: Array = INSCRIPTIONS[row.id]
	if not _eligible(row,ctx,facts,visit,inspection):
		return _status("sealed",lines[0])
	var evidence := {"characterId":ctx.characterId,"activeCharacterId":ctx.characterId,
		"guardianId":facts.guardian.creatureId,"guardianDefeatConfirmed":true,"entryEligible":true,
		"accessibleZones":facts.accessibleZones,"discoveredSiteIds":facts.discoveredSiteIds}
	var previous := Crypt.project(m,evidence,reserved)
	if previous.is_empty() or not _reciprocal(previous.approach,previous.returnApproach):
		return _status("blocked",lines[0])
	var original: Dictionary = previous.dungeon
	if original.variant.id!=row.variantId or original.returnZone!=row.zoneId \
			or not _reciprocal(original.mainPath,original.returnPath):
		return _status("blocked",lines[0])
	var candidate := Registry.generate(row.variantId,m.seed,m.level,m.difficultyIndex)
	if candidate.is_empty() or candidate.base.returnZone!=row.zoneId:
		return _status("blocked",lines[0])
	# Act I has no guardian visit overlay. Its additions do not remove floor.
	var path: Array = candidate.get("visitPath",candidate.base.mainPath)
	var back: Array = candidate.get("returnPath",candidate.base.returnPath)
	if not _reciprocal(path,back) or path.front()!=candidate.layout.entrance or path.back()!=candidate.layout.exit:
		return _status("blocked",lines[0])
	for p in path:
		if candidate.layout.tiles[p.y][p.x]!=0:
			return _status("blocked",lines[0])
	var result := _status("review",lines[1])
	result["title"] = original.variant.theme
	result["id"] = row.id
	result["variantId"] = row.variantId
	result["returnZone"] = row.zoneId
	return result

## The assembled game expands packs and their metrics in place. Accept a
## separate base from before that pass, only when all other fields agree.
static func assess_live(base: Dictionary, active: Dictionary, ctx: Dictionary, visit: Dictionary,
		inspection: Dictionary, facts: Dictionary, reserved: Array = []) -> Dictionary:
	if active.size()!=base.size() or typeof(active.get("packs"))!=TYPE_ARRAY or typeof(active.get("metrics"))!=TYPE_DICTIONARY:
		return _status("unknown")
	for key in base:
		if key not in ["packs","metrics"] and not Registry._matches(base[key],active.get(key)):
			return _status("unknown")
	return assess(base,ctx,visit,inspection,facts,reserved)
