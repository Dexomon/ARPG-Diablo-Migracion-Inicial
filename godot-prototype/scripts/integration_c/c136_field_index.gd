extends RefCounted
## One read-only index per trusted snapshot. No names or associations for locked rows.
const Guide = preload("res://scripts/integration_c/campaign_field_guide.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const SHAPES := {"arc":"Barrido","line":"Disparo","circle":"Área","disk":"Golpe cercano"}
const FILTERS := ["","disk","arc","line","circle","guardian"]
var _cards: Dictionary = {}

static func fold(value: String) -> String:
	return value.strip_edges().to_lower().replace("á","a").replace("é","e").replace("í","i").replace("ó","o").replace("ú","u").replace("ü","u")

func rebuild(entries: Array[Dictionary], known: Dictionary) -> void:
	_cards.clear()
	var zones: Array[String] = []
	for row in entries:
		if not known.has(row.id): continue
		var card := {"name":row.name,"text":row.description,"links":[],"act":-1,"shape":"","guardian":false}
		var id: String = row.targetId
		if row.kind=="bestiary":
			var creature := Creatures.get_creature(id)
			if creature.is_empty(): continue
			var boss: bool = id in Guide.Campaign.BOSSES
			var spec := Guide.Attacks.spec(creature.patternId,boss)
			card.act = creature.actIndex
			card.shape = spec.shape
			card.guardian = boss
			var title: String = "Guardián · " if boss else ""
			card.text = "Acto %d · %s\n%s%s\n%s"%[card.act+1,World.ACTS[card.act],title,SHAPES[spec.shape],Guide.counter(creature,boss)]
			if boss:
				card.text += "\nPor debajo del 40 % de vida aumenta su velocidad y su daño."
		elif row.kind=="discovery":
			var zone := World.get_zone(id)
			if zone.is_empty(): continue
			zones.append(id)
			card.name = World.display_name(id)
			card.act = zone.actIndex
			if zone.safe:
				card.text = "Zona segura · Visita registrada"
			else:
				var region := Regions.get_region(id)
				card.text = "Acto %d · %s\nNiveles %d a %d"%[card.act+1,World.ACTS[card.act],region.minLevel,region.maxLevel]
		card.query = fold(card.name+" "+card.text+" "+row.name+" "+row.description)
		_cards[row.id] = card
	for zone_id in zones:
		var zone_key := "discovery/"+zone_id
		var region := Regions.get_region(zone_id)
		if not region.is_empty():
			for profile in region.enemyArchetypes:
				for creature in Creatures.list_for_zone(zone_id,profile):
					_connect_cards(zone_key,"bestiary/"+creature.id)
		for neighbor in World.list_neighbors(zone_id):
			_connect_cards(zone_key,"discovery/"+neighbor)

func _connect_cards(a: String, b: String) -> void:
	if not _cards.has(a) or not _cards.has(b): return
	if b not in _cards[a].links: _cards[a].links.append(b)
	if a not in _cards[b].links: _cards[b].links.append(a)

func get_card(id: String) -> Dictionary:
	return _cards.get(id,{})

# The default list preserves anonymous placeholders. Additional predicates
# must never reveal whether an undiscovered creature matches.
func matches(id: String, query: String, act: int, attack: String) -> bool:
	if query.is_empty() and act==-1 and attack.is_empty(): return true
	var card := get_card(id)
	if card.is_empty() or (act!=-1 and card.act!=act): return false
	if attack=="guardian":
		if not card.guardian: return false
	elif not attack.is_empty() and attack!=card.shape: return false
	return query.is_empty() or card.query.contains(query)

func link_name(id: String) -> String:
	var card := get_card(id)
	if card.is_empty(): return ""
	return ("Zona · " if id.begins_with("discovery/") else "Enemigo · ")+str(card.name)
