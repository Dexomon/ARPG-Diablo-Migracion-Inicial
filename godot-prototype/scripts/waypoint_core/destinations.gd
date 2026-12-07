extends RefCounted
const C := preload("catalog.gd")
const W := preload("res://scripts/world_core/world_catalog.gd")
const D := preload("res://scripts/dungeons/dungeon_catalog.gd")
const VERSION := "edran-waypoint-model-1"
const KEYS := ["characterId","revision","currentZone","discoveredZoneIds","unlockedWaypointIds","availableWaypointIds","destinationReasons","atWaypointId","actorAlive","inCombat","travelBlocked","canReturn","returnReason","channelState","channelRemainingMs","channelReason"]
static func _shape(v:Variant,keys:Array)->bool:
	if typeof(v)!=TYPE_DICTIONARY or v.size()!=keys.size(): return false
	for key in v:
		if typeof(key)!=TYPE_STRING or key not in keys: return false
	return true
static func _id(v:Variant,max_length:int)->bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>max_length: return false
	for i in range(v.length()):
		var n:int=v.unicode_at(i)
		if not (n>=65 and n<=90 or n>=97 and n<=122 or n>=48 and n<=57 or n in [45,47,58,95]): return false
	return true
static func _text(v:Variant,max_length:int)->bool:
	return typeof(v)==TYPE_STRING and v.length()<=max_length
static func _int(v:Variant,lo:int,hi:int)->bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi
static func _set_valid(v:Variant,valid:Dictionary,limit:int)->bool:
	if typeof(v)!=TYPE_ARRAY or v.size()>limit: return false
	var seen:Dictionary={}
	for x in v:
		if not _id(x,24) or not valid.has(x) or seen.has(x): return false
		seen[x]=true
	return true

static func project(a:Dictionary)->Dictionary:
	if not _shape(a,KEYS) or not _id(a.characterId,80) or not _int(a.revision,0,9007199254740991): return {}
	if not _id(a.currentZone,24) or (W.get_zone(a.currentZone).is_empty() and D.get_activity(a.currentZone).is_empty() and a.currentZone!="arena"): return {}
	for key in ["actorAlive","inCombat","travelBlocked","canReturn"]:
		if typeof(a[key])!=TYPE_BOOL: return {}
	for key in ["atWaypointId","returnReason","channelReason","channelState"]:
		if not _text(a[key],180): return {}
	if a.channelState not in ["idle","channeling","cancelled"] or not _int(a.channelRemainingMs,0,60000): return {}
	if (a.channelState=="channeling")!=(a.channelRemainingMs>0): return {}
	if a.channelState=="cancelled" and a.channelReason.is_empty(): return {}
	var zones:Dictionary={}
	for z in W.list_zones(): zones[z.id]=true
	var all:Dictionary={}
	for row in C.list_waypoints(): all[row.id]=row
	if not _set_valid(a.discoveredZoneIds,zones,40) or not _set_valid(a.unlockedWaypointIds,all,36) or not _set_valid(a.availableWaypointIds,all,36): return {}
	if zones.has(a.currentZone) and a.currentZone not in a.discoveredZoneIds: return {}
	for id in a.unlockedWaypointIds:
		if all[id].zoneId not in a.discoveredZoneIds: return {}
	if a.atWaypointId!="" and (not all.has(a.atWaypointId) or all[a.atWaypointId].zoneId!=a.currentZone or a.atWaypointId not in a.unlockedWaypointIds): return {}
	if typeof(a.destinationReasons)!=TYPE_DICTIONARY or a.destinationReasons.size()>36: return {}
	for id in a.destinationReasons:
		if not _id(id,24) or not all.has(id) or not _text(a.destinationReasons[id],180) or a.destinationReasons[id].is_empty(): return {}
	for id in a.availableWaypointIds:
		if id not in a.unlockedWaypointIds or not all[id].destinationSupported or all[id].zoneId==a.currentZone or a.destinationReasons.has(id): return {}
	# Even a permissive provider cannot enable unsafe context or bypass v1.
	var source:=C.for_zone(a.currentZone)
	var supported_origin:bool=not source.is_empty() and source.destinationSupported
	var unsafe:bool=not a.actorAlive or a.inCombat or a.travelBlocked or a.channelState=="channeling"
	var rows:Array[Dictionary]=[]
	for meta in C.list_waypoints():
		var discovered:bool=meta.zoneId in a.discoveredZoneIds
		var unlocked:bool=meta.id in a.unlockedWaypointIds
		var reason:=""
		if meta.zoneId==a.currentZone: reason="Estás acá."
		elif not meta.destinationSupported: reason="Traslado no habilitado para esta región."
		elif not discovered: reason="Región sin descubrir."
		elif not unlocked: reason="Activá la piedra por contacto."
		elif not a.actorAlive: reason="Personaje no disponible."
		elif a.inCombat: reason="No podés viajar durante el combate."
		elif a.travelBlocked: reason="El viaje está bloqueado."
		elif a.channelState=="channeling": reason="Canalización en curso."
		elif not supported_origin or a.atWaypointId=="": reason="Acercate a un transportador habilitado."
		elif meta.id not in a.availableWaypointIds: reason=a.destinationReasons.get(meta.id,"Destino no autorizado.")
		var allowed:bool=reason.is_empty()
		rows.append({"waypoint":meta,"discovered":discovered,"unlocked":unlocked,"allowed":allowed,"reason":reason})
	var return_allowed:bool=a.canReturn and not unsafe and source.get("kind","")=="field" and C.HUB_ID in a.unlockedWaypointIds
	var reason:String=""
	if not return_allowed:
		if a.currentZone=="town": reason="Ya estás en el Refugio."
		elif not a.actorAlive: reason="Personaje no disponible."
		elif a.inCombat: reason="No podés regresar durante el combate."
		elif a.channelState=="channeling": reason="Canalización en curso."
		elif a.travelBlocked: reason="El regreso está bloqueado."
		elif source.get("kind","")!="field": reason="El regreso rápido sólo está disponible desde campos."
		elif C.HUB_ID not in a.unlockedWaypointIds: reason="Transportador del Refugio no activado."
		else: reason=a.returnReason if a.returnReason!="" else "Regreso no autorizado."
	return {"version":VERSION,"characterId":a.characterId,"revision":a.revision,"currentZone":a.currentZone,
		"atWaypointId":a.atWaypointId,"destinations":rows,"returnAllowed":return_allowed,"returnReason":reason,
		"channelState":a.channelState,"channelRemainingMs":a.channelRemainingMs,"channelReason":a.channelReason,
		"inCombat":a.inCombat,"travelBlocked":a.travelBlocked,"actorAlive":a.actorAlive}
