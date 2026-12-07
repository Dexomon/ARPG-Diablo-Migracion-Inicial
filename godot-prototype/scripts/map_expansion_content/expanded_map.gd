extends RefCounted
## Proyección v2. Los layouts v1 y las autoridades de actor/viaje permanecen congelados.
const Gen := preload("res://scripts/region_core/region_generator.gd")
const RV := preload("res://scripts/region_core/region_validator.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const SiteCatalog := preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner := preload("res://scripts/open_world_content/planner.gd")
const LandmarkCatalog := preload("res://scripts/landmark_core/catalog.gd")
const Director := preload("res://scripts/region_core/encounter_director.gd")
const VERSION := "edran-expanded-map-2"
const ZONES := ["town","f0","c0"]
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const HUB_PLACES := ["crypt","ruins","caverns","world","smith","cube"]
const BASE_NAMES := {
	"f0":["Linde septentrional","Calzada de la guarida","Paso de los vestigios","Senderos de corteza","Cruce de los alisos","Umbral oriental","Linde de las casas","Paso al Refugio","Pradera de regreso"],
	"c0":["Atrio de estratos","Galería hacia la mina","Roca septentrional","Cámara de humedad","Cruce de la bóveda","Cornisa de musgo","Galería de regreso","Acceso a los campos","Rincón de sondaje"]
}
# Cada distrito tiene motivo propio, nunca un actor, servicio o portal nuevo.
const ANNEX := {
	"f0":[
		["resin","Patio de la resina","settlement","Mesas de los recolectores"],
		["alder","Hondonada de los alisos","overlook","Mirador de las raíces"],
		["shelter","Casas de la Linde","settlement","Patio del techo común"],
		["watch","Prado de los mojones","marker","Señal de las dos sendas"],
		["orchard","Huerto del musgo","rest","Banco de la acequia seca"],
		["weir","Recodo de los estribos","worksite","Restos del terraplén"]
	],
	"c0":[
		["fern","Galería de helechos","overlook","Corte de la bóveda húmeda"],
		["seam","Sala de las vetas","worksite","Mesa de muestras"],
		["survey","Patio de sondaje","settlement","Restos del puesto de sondaje"],
		["column","Cámara de las columnas","marker","Mojón de la galería doble"],
		["rest","Nicho de la tregua","rest","Banco del turno"],
		["cistern","Cámara del goteo","worksite","Depósito seco"]
	]
}
const HUB_DISTRICTS := [
	["wayfarers","Patio de los derroteros","plaza","Mojón de la calzada"],
	["arrival","Atrio de llegada","plaza","Galería del arco norte"],
	["craft","Barrio de la Cal","settlement","Patio de oficios"],
	["market","Barrio de los cestos","settlement","Banco de intercambio"],
	["orchard","Huerto del Refugio","rest","Huerto protegido"],
	["commons","Patio de la lumbre","plaza","Aljibe de los viajeros"]
]

static func _point(p:Vector2i)->Dictionary:
	return {"x":p.x,"y":p.y}

static func _pos(row:Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)

static func _put(row:Dictionary,p:Vector2i)->Dictionary:
	var copy:=row.duplicate(true)
	copy.x=p.x
	copy.y=p.y
	return copy

static func _matrix(w:int,h:int,fill:int=1)->Array:
	var tiles:Array=[]
	for y in range(h):
		var row:Array=[]
		row.resize(w)
		row.fill(fill)
		tiles.append(row)
	return tiles

static func _blank(zone:String,seed:int,level:int,difficulty:int,w:int,h:int,tile:int,bw:int,bh:int)->Dictionary:
	var anchor_w:=w if bw==0 else bw
	var anchor_h:=h if bh==0 else bh
	return {"version":VERSION,"zoneId":zone,"seed":seed,"level":level,"difficultyIndex":difficulty,
		"width":w,"height":h,"tileSize":tile,
		"origin":{"x":-anchor_w*tile*.5,"y":0.0,"z":-anchor_h*tile*.5},
		"tiles":_matrix(w,h),"entrance":{},"gates":[],"spawns":[],"props":[],"paletteId":"forest",
		"source":{"version":"edran-refuge-1" if bw==0 else "edran-region-1","width":bw,"height":bh},
		"hubPlaces":[],"sites":[],"landmarks":[],"features":[],"districts":[],"routes":[],"encounters":[]}

static func _eligible(zone:String,seed:int,level:int,difficulty:int)->bool:
	return zone in ZONES and seed>=0 and seed<=4294967295 and level>=1 and level<=(70 if zone=="town" else 14) and difficulty>=0 and difficulty<=3

static func generate(zone_id:String,seed:int,level:int,difficulty_index:int)->Dictionary:
	if not _eligible(zone_id,seed,level,difficulty_index): return {}
	if zone_id=="town": return _town(seed,level,difficulty_index)
	var base:=Gen.generate(zone_id,seed,level,difficulty_index)
	if base.is_empty(): return {}
	return _regional(base)

static func from_region(layout:Dictionary)->Dictionary:
	if typeof(layout.get("zoneId"))!=TYPE_STRING or layout.zoneId not in ["f0","c0"] or not RV.validate(layout): return {}
	return _regional(layout)

static func validate(layout:Dictionary)->bool:
	if layout.size()!=23 or typeof(layout.get("version"))!=TYPE_STRING or layout.version!=VERSION or typeof(layout.get("zoneId"))!=TYPE_STRING: return false
	for k in ["seed","level","difficultyIndex","width","height","tileSize"]:
		if typeof(layout.get(k))!=TYPE_INT: return false
	if not _eligible(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex): return false
	if layout.width<1 or layout.width>128 or layout.height<1 or layout.height>64 or layout.width*layout.height>8192: return false
	for k in ["tiles","gates","spawns","props","hubPlaces","sites","landmarks","features","districts","routes","encounters"]:
		if typeof(layout.get(k))!=TYPE_ARRAY: return false
	var caps:Dictionary={"tiles":64,"gates":9,"spawns":48,"props":96,"hubPlaces":6,"sites":16,"landmarks":4,"features":16,"districts":16,"routes":8,"encounters":16}
	for k in caps:
		if layout[k].size()>caps[k]: return false
	for row in layout.tiles:
		if typeof(row)!=TYPE_ARRAY or row.size()!=layout.width: return false
	# exact() sólo recorre la forma canónica acotada, nunca recursión arbitraria.
	var expected:=generate(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	return not expected.is_empty() and SitePlanner.exact(layout,expected)

static func authority_layout(layout:Dictionary)->Dictionary:
	if not validate(layout) or layout.zoneId=="town": return {}
	return Gen.generate(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)

static func _district(zone:String,slug:String,title:String,kind:String,rect:Rect2i)->Dictionary:
	return {"id":"district/%s/%s"%[zone,slug],"name":title,"kind":kind,
		"x":rect.position.x,"y":rect.position.y,"width":rect.size.x,"height":rect.size.y}

static func _rect(row:Dictionary)->Rect2i:
	return Rect2i(row.x,row.y,row.width,row.height)

static func _partition(rect:Rect2i,cols:int,rows:int)->Array[Rect2i]:
	var out:Array[Rect2i]=[]
	for iy in range(rows):
		for ix in range(cols):
			var a:=rect.position+Vector2i(floori(float(ix)*rect.size.x/cols),floori(float(iy)*rect.size.y/rows))
			var b:=rect.position+Vector2i(floori(float(ix+1)*rect.size.x/cols),floori(float(iy+1)*rect.size.y/rows))
			out.append(Rect2i(a,b-a))
	return out

static func _floor(m:Dictionary,p:Vector2i)->bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _set_tile(m:Dictionary,p:Vector2i,value:int)->void:
	if p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1:
		m.tiles[p.y][p.x]=value

static func _carve(m:Dictionary,rect:Rect2i,value:int)->void:
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			_set_tile(m,Vector2i(x,y),value)

static func _path(vertices:Array[Vector2i])->Array[Vector2i]:
	var out:Array[Vector2i]=[vertices[0]]
	for i in range(1,vertices.size()):
		var p:=vertices[i-1]
		var q:=vertices[i]
		# Los autores suministran vértices ortogonales; sin diagonal.
		while p!=q:
			if p.x!=q.x: p.x+=signi(q.x-p.x)
			else: p.y+=signi(q.y-p.y)
			out.append(p)
	return out

static func _route(m:Dictionary,slug:String,kind:String,pair:String,vertices:Array[Vector2i],radius:int=1)->void:
	var points:Array[Dictionary]=[]
	for p in _path(vertices):
		points.append(_point(p))
		for dy in range(-radius,radius+1):
			for dx in range(-radius,radius+1):
				_set_tile(m,p+Vector2i(dx,dy),0)
	m.routes.append({"id":"route/%s/%s"%[m.zoneId,slug],"kind":kind,"pairId":pair,"points":points})

static func _gate(zone:String,dest:String,p:Vector2i)->Dictionary:
	return {"gateId":World.get_gate(zone,dest).id,"toZone":dest,"x":p.x,"y":p.y}

static func _feature(m:Dictionary,slug:String,title:String,kind:String,p:Vector2i)->void:
	m.features.append({"id":"feature/%s/%s"%[m.zoneId,slug],"name":title,"kind":kind,"x":p.x,"y":p.y})

static func _town(seed:int,level:int,difficulty:int)->Dictionary:
	var m:=_blank("town",seed,level,difficulty,31,25,3,0,0)
	_carve(m,Rect2i(1,1,29,23),0)
	# Edificios/patios sólidos: masa construida real, no una plaza repetida.
	for r in [Rect2i(2,5,4,3),Rect2i(25,5,4,3),Rect2i(2,13,4,3),Rect2i(25,13,4,3),
		Rect2i(11,14,3,3),Rect2i(17,14,3,3),Rect2i(11,10,3,2),Rect2i(17,10,3,2),
		Rect2i(2,20,4,3),Rect2i(25,20,4,3)]:
		_carve(m,r,1)
	m.entrance=_point(Vector2i(15,19))
	var gate_points:Dictionary={"f0":Vector2i(10,5),"f1":Vector2i(12,5),"f2":Vector2i(14,5),"f3":Vector2i(16,5),"f4":Vector2i(18,5),
		"i0":Vector2i(4,9),"i1":Vector2i(26,9),"i2":Vector2i(4,17),"i3":Vector2i(26,17)}
	for dest in World.list_neighbors("town"): m.gates.append(_gate("town",dest,gate_points[dest]))
	var markers:Array[Vector2i]=[Vector2i(11,8),Vector2i(15,2),Vector2i(19,8),Vector2i(15,8),Vector2i(5,12),Vector2i(25,12)]
	for i in range(HUB_PLACES.size()):
		m.hubPlaces.append({"id":HUB_PLACES[i],"x":markers[i].x,"y":markers[i].y})
	var blocks:=_partition(Rect2i(1,1,29,23),2,3)
	var feature_points:Array[Vector2i]=[Vector2i(4,2),Vector2i(26,2),Vector2i(6,11),Vector2i(24,11),Vector2i(12,19),Vector2i(19,19)]
	for i in range(6):
		var row:Array=HUB_DISTRICTS[i]
		m.districts.append(_district("town",row[0],row[1],row[2],blocks[i]))
		_feature(m,row[0],row[3],row[2],feature_points[i])
	var a:=Vector2i(8,3)
	var b:=Vector2i(8,21)
	_route(m,"calzada","primary","loop/town", [a,b])
	_route(m,"patios","alternate","loop/town",[a,Vector2i(22,3),Vector2i(22,21),b])
	_route(m,"plaza","link","",[Vector2i(8,12),Vector2i(22,12)],0)
	return m

static func _block(blocked:Dictionary,p:Vector2i,distance:int)->void:
	for dy in range(1-distance,distance):
		for dx in range(1-distance,distance):
			if absi(dx)+absi(dy)<distance: blocked[p+Vector2i(dx,dy)]=true

static func _wide(m:Dictionary,p:Vector2i)->bool:
	if not _floor(m,p): return false
	for d in DIRS:
		if not _floor(m,p+d): return false
	return true

static func _pick(m:Dictionary,rect:Rect2i,blocked:Dictionary,rng:Director.LocalRng)->Vector2i:
	var choices:Array[Vector2i]=[]
	for y in range(rect.position.y+1,rect.end.y-1):
		for x in range(rect.position.x+1,rect.end.x-1):
			var p:=Vector2i(x,y)
			if not blocked.has(p) and _wide(m,p): choices.append(p)
	return Vector2i(-1,-1) if choices.is_empty() else choices[rng.pick(choices.size())]

static func _pick_near(m:Dictionary,rects:Array[Rect2i],index:int,blocked:Dictionary,rng:Director.LocalRng)->Vector2i:
	for i in range(rects.size()):
		var p:=_pick(m,rects[(i+index)%rects.size()],blocked,rng)
		if p.x>=0: return p
	return Vector2i(-1,-1)

static func _access(m:Dictionary,base:Dictionary,target:Vector2i,reserved:Dictionary,slug:String)->bool:
	# Escoger la primera fila válida cerca del acceso previsto, no perforar un gate.
	for delta in range(0,base.height):
		for sign_ in [1,-1]:
			var y:=target.y+delta*int(sign_)
			if y<3 or y>=base.height-3 or (y<base.height/2)!=(target.y<base.height/2): continue
			var x:int=base.width-2
			while x>=1 and base.tiles[y][x]!=0: x-=1
			if x<1: continue
			var join:=Vector2i(x,y)
			var candidate:=_path([join,Vector2i(target.x,y),target])
			var safe:=true
			for p in candidate:
				if reserved.has(p): safe=false;break
			if not safe: continue
			_route(m,slug,"access","",[join,Vector2i(target.x,y),target])
			return true
	return false

static func _regional(base:Dictionary)->Dictionary:
	var zone:String=base.zoneId
	var bw:int=base.width
	var bh:int=base.height
	var base_floor:=_count(base.tiles)
	var annex_width:=clampi(ceili(base_floor/(bh*(.75 if zone=="f0" else .55))),30 if zone=="f0" else 28,bw)
	var m:=_blank(zone,base.seed,base.level,base.difficultyIndex,bw+annex_width,bh,9 if zone=="f0" else 6,bw,bh)
	for y in range(bh):
		for x in range(bw):
			m.tiles[y][x]=base.tiles[y][x]
	m.entrance=base.entrance.duplicate(true)
	m.gates=base.gates.duplicate(true)
	m.props=base.props.duplicate(true)
	var base_rects:=_partition(Rect2i(1,1,bw-2,bh-2),3,3)
	for i in range(9):
		m.districts.append(_district(zone,"core-%d"%i,BASE_NAMES[zone][i],"core",base_rects[i]))
	var rng:=Director.LocalRng.new(base.seed ^ (0x88A25C73 if zone=="f0" else 0x1A3C44DD))
	var annex:=_partition(Rect2i(bw-1,1,annex_width,bh-2),2,3)
	var centers:Array[Vector2i]=[]
	for i in range(6):
		var r:=annex[i]
		var center:=r.position+Vector2i(r.size.x/2,r.size.y/2)
		centers.append(center)
		var spec:Array=ANNEX[zone][i]
		m.districts.append(_district(zone,spec[0],spec[1],spec[2],r))
		# Bordes de cámara escalonados, alternancia de nichos y pilares bajos.
		var inner:=r.grow(-1 if zone=="f0" else -2)
		for y in range(inner.position.y,inner.end.y):
			for x in range(inner.position.x,inner.end.x):
				var edge_x:=mini(x-inner.position.x,inner.end.x-1-x)
				var edge_y:=mini(y-inner.position.y,inner.end.y-1-y)
				if edge_x+edge_y<(2 if zone=="c0" else 1): continue
				_set_tile(m,Vector2i(x,y),0)
		var shift:=(-1 if rng.pick(2)==0 else 1)
		var island:=center+Vector2i(shift*(r.size.x/4),-r.size.y/4)
		_carve(m,Rect2i(island,Vector2i(2+(i%2),2)),1)
	# Anillo principal y ramal alternativo realmente disjuntos por interiores.
	var pair:="loop/"+zone
	_route(m,"linde","primary",pair,[centers[0],centers[2],centers[4]])
	_route(m,"circuito","alternate",pair,[centers[0],centers[1],centers[3],centers[5],centers[4]])
	_route(m,"travesia","link","",[centers[2],centers[3]])
	# Retener una parte de los sitios v1. Los otros se trasladan a lugares con identidad.
	var old_sites:=SitePlanner.plan_report(base,SiteCatalog.list_for_zone(zone))
	var retained:Dictionary={}
	var site_index:=0
	for site in old_sites.placements:
		if site_index%2==0 and site.siteId not in ["site/f0/shelter","site/f0/trail","site/f0/secret","site/c0/secret"]:
			retained[site.siteId]=_pos(site)
		site_index+=1
	var access_blocked:Dictionary={}
	for row in [m.entrance]+m.gates+m.props+base.spawns:
		_block(access_blocked,_pos(row),2)
	for p in retained.values(): _block(access_blocked,p,2)
	if not _access(m,base,centers[0],access_blocked,"entrada-norte") or not _access(m,base,centers[4],access_blocked,"entrada-sur"): return {}
	# Reserva explícita de rutas y todo punto existente. Los spawns se mueven por ID,
	# no se regeneran perfiles ni se altera su número.
	var blocked:Dictionary={}
	for route in m.routes:
		for row in route.points: _block(blocked,_pos(row),2)
	for row in [m.entrance]+m.gates: _block(blocked,_pos(row),4)
	for row in m.props: _block(blocked,_pos(row),3)
	var keep:=ceili(base.spawns.size()*.5)
	for i in range(keep):
		_block(blocked,_pos(base.spawns[i]),3)
	for p in retained.values(): _block(blocked,p,3)
	# Reservar identidad por distrito antes de otros puntos.
	for i in range(6):
		var spec:Array=ANNEX[zone][i]
		var p:=_pick(m,annex[i],blocked,rng)
		if p.x<0: return {}
		_feature(m,spec[0],spec[3],spec[2],p)
		_block(blocked,p,3)
	# Reservar los landmarks y los motivos narrativos antes de distribuir hostiles.
	var k:=0
	for spec in LandmarkCatalog.list_for_zone(zone):
		var index:=(k*2+1)%6
		var p:=_pick_near(m,annex,index,blocked,rng)
		if p.x<0: return {}
		m.landmarks.append({"landmarkId":spec.id,"x":p.x,"y":p.y})
		_block(blocked,p,3)
		k+=1
	k=0
	for spec in SiteCatalog.list_for_zone(zone):
		var p:Vector2i
		if retained.has(spec.id):
			p=retained[spec.id]
		else:
			var index:=(k*5+int(base.seed%6))%6
			p=_pick_near(m,annex,index,blocked,rng)
			if p.x<0: return {}
			_block(blocked,p,3)
		m.sites.append({"siteId":spec.id,"x":p.x,"y":p.y,"sector":SitePlanner.sector(p.x,p.y,m.width,m.height)})
		k+=1
	for i in range(base.spawns.size()):
		var original:Dictionary=base.spawns[i]
		if i<keep:
			m.spawns.append(original.duplicate(true))
			continue
		var index:=(i-keep)%6
		var p:=_pick_near(m,annex,index,blocked,rng)
		if p.x<0: return {}
		m.spawns.append(_put(original,p))
		_block(blocked,p,2)
	_add_orientation(m,blocked)
	for district in m.districts:
		var ids:Array[String]=[]
		var r:=_rect(district)
		for spawn in m.spawns:
			if r.has_point(_pos(spawn)): ids.append(spawn.id)
		if not ids.is_empty():
			m.encounters.append({"id":"encounter/%s/%s"%[zone,district.id.get_slice("/",2)],"districtId":district.id,"baseSpawnIds":ids})
	return m

static func _count(tiles:Array)->int:
	var n:=0
	for row in tiles:
		for v in row:
			if v==0: n+=1
	return n

# Señales ambientales adicionales sólo si una zona queda lejos de toda referencia.
# BFS multi-fuente sobre la distancia real de camino, no el radio euclídeo.
static func _distance_field(m:Dictionary)->Dictionary:
	var q:Array[Vector2i]=[]
	var distances:Dictionary={}
	for row in [m.entrance]+m.gates+m.hubPlaces+m.spawns+m.sites+m.landmarks+m.features:
		var p:=_pos(row)
		if not distances.has(p):
			distances[p]=0
			q.append(p)
	var head:=0
	while head<q.size():
		var p:=q[head]
		head+=1
		var d:int=distances[p]+1
		for v in DIRS:
			var next:Vector2i=p+v
			if _floor(m,next) and not distances.has(next):
				distances[next]=d
				q.append(next)
	return distances

static func _distance_max(m:Dictionary)->int:
	var longest:=0
	for d in _distance_field(m).values(): longest=maxi(longest,d)
	return longest

static func _add_orientation(m:Dictionary,blocked:Dictionary)->void:
	for row in m.spawns: _block(blocked,_pos(row),3)
	var names:Array=["Marca de la corteza","Piedra del recodo","Banco de los senderistas","Señal de la linde","Mojón del aliso","Vestigio del cercado","Poste del claro","Hito de la hondonada","Losa del camino","Piedra de regreso"] if m.zoneId=="f0" else ["Marca del estrato","Losa de la bóveda","Banco de los sondadores","Señal del recodo","Mojón de la veta","Vestigio del soporte","Poste de la galería","Hito de la cámara","Losa de humedad","Piedra de retorno"]
	for i in range(names.size()):
		var distances:=_distance_field(m)
		var maximum:=0
		var best_distance:=0
		var best:=Vector2i(-1,-1)
		# FIFO no determina empates: recorrer siempre en orden fila/columna.
		for y in range(1,m.height-1):
			for x in range(1,m.width-1):
				var p:=Vector2i(x,y)
				var d:int=distances.get(p,0)
				maximum=maxi(maximum,d)
				if d>best_distance and not blocked.has(p) and _wide(m,p):
					best_distance=d
					best=p
		if maximum<=24 or best_distance<12: return
		_feature(m,"orientation-%02d"%i,names[i],"marker",best)
		_block(blocked,best,3)

static func metrics(layout:Dictionary)->Dictionary:
	if not validate(layout): return {}
	var m:=layout
	var n:=_count(m.tiles)
	var area:int=n*m.tileSize*m.tileSize
	var baseline:=2500
	var annex_cells:=0
	var annex_spawns:=0
	var annex_sites:=0
	if m.zoneId!="town":
		var base:=Gen.generate(m.zoneId,m.seed,m.level,m.difficultyIndex)
		baseline=_count(base.tiles)*m.tileSize*m.tileSize
		for y in range(m.height):
			for x in range(m.source.width,m.width):
				if m.tiles[y][x]==0: annex_cells+=1
		for row in m.spawns:
			if row.x>=m.source.width: annex_spawns+=1
		for row in m.sites:
			if row.x>=m.source.width: annex_sites+=1
	return {"baseAreaM2":baseline,"walkableAreaM2":area,"areaRatioPermille":floori(1000.0*area/baseline),
		"floorCells":n,"annexFloorCells":annex_cells,"annexSpawns":annex_spawns,"annexSites":annex_sites,
		"maxFeatureDistanceCells":_distance_max(m),"routeCount":m.routes.size(),"districtCount":m.districts.size()}
