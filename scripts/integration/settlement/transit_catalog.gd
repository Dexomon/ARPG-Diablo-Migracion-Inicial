extends RefCounted
## Normal campaign's settlement transport. Separate from the old region graph.
const Places=preload("res://scripts/integration_c/encargo_settlements.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const World=preload("res://scripts/world_core/world_catalog.gd")
const REFUGES=["Refugio de Lúvara","Refugio de Neral","Refugio del Umbral","Refugio de la Frontera","Refugio de la Hondura"]
const TERRITORIES=["Lúvara","Neral","Montes del Umbral","Frontera central","Límite de la Hondura"]
const PREFIXES=["f","h","c","r","m"]

static func hub(act:int)->String:
	return "town" if act==0 else "refuge/"+str(act)

static func get_stop(id:String,all_stops:bool=false)->Dictionary:
	for act in range(5):
		if id==hub(act):
			return {"id":id,"name":REFUGES[act],"act":act,"anchor":"town","kind":"refuge","level":act*14+1}
		var field:="f"+str(act)
		if id==field:
			return {"id":id,"name":"Piedra · "+World.display_name(field),"act":act,"anchor":field,"kind":"field","level":act*14+1}
		for prefix in PREFIXES:
			var zone:String=prefix+str(act)
			if id=="village/"+zone:
				return {"id":id,"name":Places.PLACES[zone].name,"act":act,"anchor":zone,"kind":"village","level":act*14+1}
	# Side regions are temporary Admin destinations, never discoveries.
	if all_stops:
		var region:=Regions.get_region(id)
		if not region.is_empty():
			return {"id":id,"name":"Región · "+World.display_name(id),"act":region.actIndex,"anchor":id,"kind":"region","level":region.minLevel}
	return {}

static func stops(act:int,all_stops:bool=false)->Array[Dictionary]:
	if act<0 or act>4:return []
	var result:Array[Dictionary]=[get_stop(hub(act)),get_stop("f"+str(act))]
	for prefix in PREFIXES:result.append(get_stop("village/"+prefix+str(act)))
	if all_stops:
		for prefix in World.PREFIXES:
			if prefix!="f":result.append(get_stop(prefix+str(act),true))
	return result

static func valid_discoveries(value:Variant)->bool:
	if not value is Array or value.size()>29:return false
	var seen:Dictionary={}
	for id in value:
		if not id is String or seen.has(id):return false
		var stop:=get_stop(id)
		if stop.is_empty() or stop.kind=="field" or id=="town":return false
		seen[id]=true
	return true

static func unlocked(id:String,stones:Array,settlements:Array,admin:bool=false)->bool:
	var stop:=get_stop(id,admin)
	if stop.is_empty():return false
	if admin or id=="town":return true
	if stop.kind=="field":return id in stones
	if id in settlements:return true
	if stop.kind=="refuge":
		# Reaching an active stone or village grants its regional refuge.
		if "f"+str(stop.act) in stones:return true
		for prefix in PREFIXES:
			if "village/"+prefix+str(stop.act) in settlements:return true
	return false
