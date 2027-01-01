extends RefCounted
## A projection of existing contracts. No receipts, new gates or travel authority.
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Watch = preload("res://scripts/campaign_encounter_core/catalog.gd")
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const Elements = preload("res://scripts/integration/elemental_channels.gd")
const DODGE := {
	"disk":"Salí del círculo que rodea al enemigo.",
	"arc":"Cruzá el borde del abanico o pasá a su espalda.",
	"line":"Movete de costado para salir de la línea.",
	"circle":"Dejá el área marcada antes de que caiga el golpe."
}
const PHASES := "Por debajo del 70 % puede llamar refuerzos. Por debajo del 15 % levanta un escudo y prepara un pulso si te acercás."
const TIPS := {
	"goblin":"Dejá una salida libre cuando se junten varios trasgos.",
	"wolf":"Cambiá de dirección cuando cierre la distancia.",
	"spider":"No retrocedas a ciegas hacia otra araña.",
	"archer":"Usá las esquinas para cortar su línea de tiro.",
	"treant":"Esperá el barrido antes de acercarte.",
	"wolfdark":"Evitá quedar entre dos huargos.",
	"cultist":"Si está marcado como invocador, cortá el flujo de esbirros derrotándolo primero.",
	"skeleton":"Atraé a la primera fila antes de cruzar un paso estrecho.",
	"bat":"Salí del centro de la bandada para ver el suelo.",
	"mage":"Separá los círculos moviéndote hacia terreno libre.",
	"ogre":"Reservá la esquiva para el final del aviso.",
	"scorp":"Conservá una salida lateral al cruzar pasos estrechos.",
	"ghoul":"Si se amontonan, hacelos cruzar una entrada de a uno.",
	"archerS":"Separá a los arqueros de los escudos que los cubren.",
	"ghost":"Buscá la marca de invocador antes de elegir el primer blanco.",
	"golem":"Atacá durante la recuperación del barrido.",
	"frostwolf":"Evitá correr en línea recta junto a una pared.",
	"wraith":"Buscá cobertura antes de atacar a distancia.",
	"knight":"Rodealo cuando fije el abanico.",
	"imp":"No te alejes siguiendo la misma línea del disparo.",
	"lavaImp":"Dejá espacio entre dos marcas consecutivas.",
	"slime":"No te encierres en una esquina al intentar separarlas."
}

static func destinations(obj: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var target: String = obj.targetId
	match obj.kind:
		"talk","interact":
			var npc := Campaign.npc(target)
			if not npc.is_empty(): result.append(npc.zoneId)
		"discover": result.append(target)
		"defeat":
			if target=="élite":
				for prefix in World.PREFIXES:
					var id: String = prefix+str(obj.act)
					if not candidates(id,obj).is_empty(): result.append(id)
			elif target in Campaign.BOSSES: result.append("l"+str(obj.act))
			else: result.append(target)
	return result

static func candidates(zone: String, obj: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var region := Regions.get_region(zone)
	if region.is_empty() or region.actIndex!=obj.act: return result
	if obj.targetId=="élite":
		if obj.act==0: return Watch.list_for_zone(zone)
		return Creatures.list_for_zone(zone,"élite")
	if obj.targetId in Campaign.BOSSES:
		for entry in Creatures.list_for_zone(zone,"jefe"):
			if entry.id==obj.targetId: result.append(entry)
		return result
	return Creatures.list_for_zone(zone,"normal")

static func route(origin: String, destination: String) -> Array[String]:
	var path: Array[String] = []
	if World.get_zone(origin).is_empty() or World.get_zone(destination).is_empty(): return path
	var previous := {}
	previous[origin] = ""
	var queue: Array[String] = [origin]
	var cursor := 0
	while cursor<queue.size() and not previous.has(destination):
		var at := queue[cursor]
		cursor += 1
		for neighbor in World.list_neighbors(at):
			if previous.has(neighbor): continue
			previous[neighbor] = at
			queue.append(neighbor)
	if not previous.has(destination): return path
	var step := destination
	while not step.is_empty():
		path.push_front(step)
		step = previous[step]
	return path

static func directions(origin: String, destination: String) -> String:
	var steps := route(origin,destination)
	if steps.is_empty(): return "Consultá las salidas disponibles en el mapa."
	var names := PackedStringArray()
	for id in steps: names.append(World.display_name(id))
	var line := " → ".join(names)
	if steps.size()>1: line += "\nTab abre el mapa local. Revisá el acceso antes de salir."
	var region := Regions.get_region(destination)
	if not region.is_empty(): line += "\nNivel mínimo de la zona · %d"%region.minLevel
	return line

static func order(obj: Dictionary, progress: int) -> String:
	var left := maxi(0,int(obj.count)-progress)
	match obj.kind:
		"talk","interact":
			return "Hablá con %s en %s."%[Campaign.npc(obj.targetId).name,World.display_name(Campaign.npc(obj.targetId).zoneId)]
		"discover":
			return "Entrá en %s."%World.display_name(obj.targetId)
		"defeat":
			if obj.targetId in Campaign.BOSSES:
				return "Derrotá a %s en %s."%[Creatures.get_creature(obj.targetId).name,World.display_name("l"+str(obj.act))]
			if obj.targetId=="élite":
				if obj.act==0: return "Vigías pendientes · %d. Solo cuentan los vigías de campaña. Si no quedan, explorá otra región del bosque."%left
				return "Élites pendientes · %d. Buscá grupos de este acto y priorizá a sus élites."%left
			return "Bajas pendientes en %s · %d. Las bajas de otras zonas no cuentan."%[World.display_name(obj.targetId),left]
	return ""

static func counter(entry: Dictionary, guardian: bool) -> String:
	var id: String = entry.get("creatureId",entry.get("id",""))
	var spec := Attacks.spec(entry.patternId,guardian)
	var channel := Elements.channel(id)
	var damage: String = channel.label
	if channel.fraction>0:
		damage += " %d %% · Físico %d %%"%[roundi(100*channel.fraction),roundi(100*(1.0-channel.fraction))]
	var hint: String = DODGE.get(spec.shape,"")
	var extra: String = PHASES if guardian else TIPS.get(id.get_slice("-",1),"")
	return "%s\n%s\nAlcance %.1f m · Aviso %.2f s · Recuperación %.2f s\n%s"%[hint,extra,spec.range,spec.windup,spec.recovery,damage]
