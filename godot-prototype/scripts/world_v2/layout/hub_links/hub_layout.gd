extends "res://scripts/world_v2/layout/forest_layout.gd"
## Safe candidate hubs; no actual service, visit, travel or permission.
const HUBS := {
	"hub/act-0":{"style":"forest-hub","names":["Patio del Alba","Plaza de los guías","Pórtico del bosque"]},
	"hub/act-1":{"style":"ash-hub","names":["Pozo de Sahran","Patio de las caravanas","Pórtico de las dunas"]},
	"hub/act-2":{"style":"frost-hub","names":["Patio del Bastión","Refugio del Paso Blanco","Pórtico del viento"]},
	"hub/act-3":{"style":"citadel-hub","names":["Patio de la guardia","Plaza de los oficios","Pórtico de la ciudadela"]},
	"hub/act-4":{"style":"abyss-hub","names":["Atrio del umbral","Refugio de los fragmentos","Pórtico de los cuatro"]}
}

static func generate_hub(id: String,seed: int) -> Dictionary:
	if not HUBS.has(id) or seed<0 or seed>4294967295:
		return {}
	var hub := World.get_hub(id)
	if hub.is_empty():
		return {}
	var m := {"version":VERSION,"zoneId":id,"seed":seed,"level":int(hub.actIndex)*14+1,"difficultyIndex":0,"width":64,"height":44,"tileSize":6,"origin":{"x":-192.0,"y":0.0,"z":-132.0},"style":HUBS[id].style,"tiles":[],"entrance":{},"gates":[],"waypoint":{},"sites":[],"sectors":[],"routes":[],"guardian":{},"packs":[],"metrics":{}}
	for y in range(m.height):
		var row: Array=[]
		row.resize(m.width)
		row.fill(1)
		m.tiles.append(row)
	var taken := {}
	for i in range(3):
		var p := Vector2i(12+i*20,22)
		p.y+=_rank(m,p)%3-1
		var room := {"id":"sector-v2/%s/%d"%[id,i],"name":HUBS[id].names[i],"x":p.x,"y":p.y,"w":18,"h":26}
		m.sectors.append(room)
		var rect := _room_bounds(room)
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				_carve(m,Vector2i(x,y))
	for i in range(2):
		var p := _pos(m.sectors[i])
		var end := _pos(m.sectors[i+1])
		var points: Array=[]
		while true:
			points.append(_point(p))
			for dy in range(-1,2):
				for dx in range(-1,2):
					_carve(m,p+Vector2i(dx,dy))
			_reserve(taken,p,1)
			if p==end:
				break
			if p.x!=end.x:
				p.x+=signi(end.x-p.x)
			else:
				p.y+=signi(end.y-p.y)
		m.routes.append({"id":"route-v2/%s/%d-%d"%[id,i,i+1],"from":m.sectors[i].id,"to":m.sectors[i+1].id,"points":points})
	m.entrance=_point(_pos(m.sectors[1]))
	var neighbors := World.neighbors(id)
	if neighbors.size()!=2:
		return {}
	for i in range(neighbors.size()):
		var dest: String=neighbors[i]
		var p := _pos(m.sectors[i*2])+Vector2i(0,6)
		var gate := World.gate(id,dest)
		if not _floor(m,p) or gate.is_empty():
			return {}
		m.gates.append({"x":p.x,"y":p.y,"toZone":dest,"gateId":gate.id,"returnGateId":gate.returnGateId})
	var stone := _pos(m.sectors[1])+Vector2i(0,-7)
	m.waypoint={"id":"waypoint/"+id,"x":stone.x,"y":stone.y}
	var count := 0
	for row in m.tiles:
		count+=row.count(0)
	m.metrics={"floorCount":count,"target":0,"memberCount":0,"familyCount":0,"densityPer1000":0}
	return m
