extends Node3D
## A visit is an annex of the current region. No new world IDs or map unlocks.
const Architecture = preload("res://scripts/world_detail/architecture.gd")
const Citizen = preload("res://scripts/integration_c/encargo_citizen.gd")
const Districts = preload("res://scripts/integration_c/encargo_districts.gd")
var _wardrobe := RandomNumberGenerator.new()
var _street_index := 0
const Lineages = preload("res://scripts/integration_c/encargo_lineages.gd")
const SURVEYOR_OFFSET := Vector3(-.5,0,-7.5)
const Roster = preload("res://scripts/towns_c/roster.gd")
const PLACES = preload("res://scripts/integration_c/encargo_settlements.gd").PLACES
const Crafts = preload("res://scripts/integration_c/encargo_crafts.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const ROUTES := "fhcrm"
var _zone_id: String
const EXIT := Vector3(0,0,19)
const SPAWN := Vector3(0,.1,16)
const TRANSIT := Vector3(5,0,19)
const WOOD := Color("513627")
const LAMP := Color("ffca6c")
var _groups := {}
var _people: Array[Dictionary] = []
var _plaza: Vector3
var _plan: Dictionary
var _wall: Color
var _roof: Color
var _accent: Color
var _act: int
var _time := 0.0
var _spin: Node3D
var _hero

static func point(xz: Array) -> Vector3:
	return Vector3(xz[0],0,xz[1])

static func signpost(parent: Node3D, at: Vector3, caption: String) -> Node3D:
	var marker := Node3D.new()
	parent.add_child(marker)
	marker.position = at
	for data in [[Vector3(.18,2.4,.18),1.2,WOOD],[Vector3(1.8,.43,.15),1.82,Color("825735")],[Vector3(.32,.32,.32),2.46,LAMP]]:
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = data[0]
		var material := StandardMaterial3D.new()
		material.albedo_color = data[2]
		box.material = material
		mesh.mesh = box
		mesh.position.y = data[1]
		marker.add_child(mesh)
	var label := Label3D.new()
	label.text = caption
	label.font_size = 34
	label.pixel_size = .009
	label.outline_size = 8
	label.modulate = Color("ffe2a5")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 2.98
	label.visibility_range_end = 32
	marker.add_child(label)
	return marker

func _part(at: Vector3, size: Vector3, tint: Color, yaw: float = 0.0, shape: String = "box", roll: float = 0.0) -> void:
	if not _groups.has(shape):
		_groups[shape] = []
	var finish := Architecture.Kind.STONE
	if tint == LAMP or tint == _accent:
		finish = Architecture.Kind.FLAT
	elif tint == WOOD:
		finish = Architecture.Kind.WOOD
	elif shape == "roof" or tint == _roof:
		finish = Architecture.Kind.ROOF
	_groups[shape].append([Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,roll)*Basis.from_scale(size),at),tint,finish])

func _batch() -> void:
	var mat := Architecture.material(Architecture.Kind.INSTANCED,_act)
	for key in _groups:
		var mesh: PrimitiveMesh
		if key=="box":
			mesh = BoxMesh.new()
		elif key=="roof":
			var roof := PrismMesh.new()
			roof.size = Vector3.ONE
			mesh = roof
		else:
			var round_mesh := CylinderMesh.new()
			round_mesh.height = 1
			round_mesh.radial_segments = 12 if key=="round" else 6
			round_mesh.bottom_radius = .5
			round_mesh.top_radius = .5 if key=="round" else 0.0
			mesh = round_mesh
		mesh.material = mat
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.use_custom_data = true
		batch.mesh = mesh
		batch.instance_count = _groups[key].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,_groups[key][i][0])
			batch.set_instance_color(i,_groups[key][i][1])
			batch.set_instance_custom_data(i,Color(float(_groups[key][i][2])/3.0,0,0,1))
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		add_child(node)
	_groups.clear()

func _solid(p: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	hit.shape = box
	body.add_child(hit)
	body.position = p
	body.rotation.y = yaw
	add_child(body)

func _street(a: Vector3, b: Vector3) -> void:
	var d := b-a
	var yaw := atan2(d.x,d.z)
	var edge := Vector3(d.z,0,-d.x).normalized()
	var paving := _wall.lightened(.13)
	_part((a+b)*.5,Vector3(2.4,.03,d.length()),paving.darkened(.23),yaw)
	var count := ceili(d.length()/.8)
	for i in count:
		var p := a.lerp(b,(i+.5)/count)
		for side in [-1,1]:
			_part(p+edge*side*.58+Vector3.UP*.02,Vector3(1.11,.03,d.length()/count-.03),paving.darkened(.03*((i+side+5)%5)),yaw)

func _horizon(p: Vector3, height: float, n: int) -> void:
	match _act:
		0: # Lúvara, canopy and dark trunks
			_part(p+Vector3.UP*1.45,Vector3(.52,3,.52),WOOD)
			for j in 3:
				var w := 4.2-j
				_part(p+Vector3.UP*(height*.48+j*1.14),Vector3(w,3.26,w),_roof.lightened(.06*j),0,"spire")
		1: # Neral, horizontally layered red sandstone
			for j in 3:
				var w := 4.45-j*.81
				_part(p+Vector3.UP*(height*(j+.5)/3),Vector3(w,height/3+.01,w),_wall.darkened(.35-.1*j),.35,"round")
		2: # Snow crust on the highest ridges
			_part(p+Vector3.UP*height*.72,Vector3(4.4,height*1.44,4.4),_roof,0,"spire")
			_part(p+Vector3.UP*height*1.2,Vector3(1.65,height*.52,1.65),Color("e5f6ff"),0,"spire")
		3: # Broken courses along the old citadel
			_part(p+Vector3.UP*height*.5,Vector3(2.5,height,2.5),_wall.darkened(.47))
			if n%3==0:
				_part(p+Vector3.UP*height,Vector3(3.07,.55,3.07),_roof)
				for x in [-1,1]:
					_part(p+Vector3(x,height+.48,0),Vector3(.44,.78,2.7),_wall)
		4: # Obsidian and veins at the edge of the breach
			_part(p+Vector3.UP*height*.6,Vector3(2.45,height*1.28,2.45),_roof.darkened(.39),.48,"spire",.23*sin(n))
			if n%3==0:
				_part(p+Vector3.UP*height*.47,Vector3(2.74,.09,2.74),_accent,.48,"round")

func _yard(p: Vector3, right: Vector3, front: Vector3, yaw: float, index: int) -> void:
	# Keep the opening and the direct walkway clear.
	var side := 1.0 if index%2==0 else -1.0
	var at := p+right*side*1.63+front*.56
	match _act:
		0:
			_part(at+Vector3.UP*.25,Vector3(1.08,.5,.7),WOOD,yaw)
			for k in 4:
				_part(at+right*(k-1.5)*.23+Vector3.UP*.69,Vector3(.32,.49,.42),_accent if k==2 else _roof,yaw,"spire")
		1:
			_part(at+Vector3.UP*.41,Vector3(.78,.82,.78),_roof,0,"round")
			_part(at+Vector3.UP*.84,Vector3(.56,.16,.56),_accent,0,"round")
		2:
			for k in 3:
				_part(at+Vector3.UP*(.15+k*.25),Vector3(1.05,.21,.55),WOOD,yaw)
			_part(at+Vector3.UP*.8,Vector3(1.09,.12,.6),Color("e2f0fb"),yaw)
		3:
			for k in 2:
				_part(at+Vector3.UP*(.26+k*.52),Vector3(.87,.51,.82),WOOD,yaw)
				_part(at+Vector3.UP*(.26+k*.52),Vector3(.88,.09,.84),_accent,yaw)
		4:
			_part(at+Vector3.UP*.55,Vector3(.46,1.1,.46),_wall,yaw)
			_part(at+Vector3.UP*1.31,Vector3(.34,.52,.34),_accent,0,"spire")

func _house(p: Vector3, index: int, church: bool) -> void:
	var front := (_plaza-p).normalized()
	var right := Vector3(front.z,0,-front.x)
	var yaw := atan2(front.x,front.z)
	var width := 6.0 if church else 4.4+float(index%3)*.42
	var height := 4.5 if church else 2.6+.42*((index+_act)%3)
	var depth := 6.0 if church else 4.0
	var door := p+front*(depth*.5)
	var wall := _wall.lightened(.055*(index%3))
	_street(_plaza,door)
	_solid(p+Vector3.UP*height*.5,Vector3(width,height,depth),yaw)
	_part(p+Vector3.UP*height*.5,Vector3(width,height,depth),wall,yaw)
	_part(p+Vector3.UP*.29,Vector3(width+.18,.58,depth+.18),wall.darkened(.46),yaw)
	var roof_h := 2.65 if _act==2 else 1.58
	if _act==1 and not church:
		# Flat parapets and rain collectors above the limewashed courtyard.
		_part(p+Vector3.UP*height,Vector3(width+.3,.34,depth+.3),_roof,yaw)
		for side in [-1,1]:
			_part(p+Vector3.UP*(height+.26)+right*side*(width*.5-.13),Vector3(.24,.5,depth),wall,yaw)
		_part(p-right*.85+Vector3.UP*(height+.55),Vector3(1.5,.76,1.5),_accent.darkened(.25),0,"round")
	elif _act==3 and not church:
		_part(p+Vector3.UP*height,Vector3(width+.38,.46,depth+.36),_roof,yaw)
		for j in 4:
			_part(p+right*(j-1.5)*width*.26+front*1.68+Vector3.UP*(height+.58),Vector3(.66,.76,.65),wall,yaw)
	elif _act==4 and not church:
		_part(p+Vector3.UP*(height+1.2),Vector3(width*1.5,2.5,depth*1.5),_roof,yaw,"spire")
	else:
		_part(p+Vector3.UP*(height+roof_h*.5),Vector3(width+.7,roof_h,depth+.72),_roof,yaw,"roof")
	for s in [-1,1]:
		var post: Vector3 = door+right*s*(width*.5-.1)
		_part(post+Vector3.UP*height*.5,Vector3(.22,height,.28),WOOD,yaw)
		var win: Vector3 = door+right*s*width*.29+Vector3.UP*1.54+front*.08
		_part(win,Vector3(.81,1.08,.18),WOOD,yaw)
		_part(win+front*.106,Vector3(.62,.79,.08),LAMP,yaw)
		_part(win+front*.16,Vector3(.08,.88,.08),WOOD,yaw)
		_part(win+front*.17,Vector3(.7,.08,.08),WOOD,yaw)
	_part(door+Vector3.UP+front*.08,Vector3(1.16,2,.23),WOOD,yaw)
	_part(door+Vector3.UP*2.16,Vector3(width,.19,.25),WOOD,yaw)
	_part(door+Vector3.UP*.1+front*.36,Vector3(1.62,.2,.66),wall,yaw)
	_part(door+Vector3.UP*1.03+front*.24+right*.35,Vector3.ONE*.12,_accent)
	if not church:
		_yard(door,right,front,yaw,index)
		# The street profile echoes the trade of the route.
		match _zone_id.left(1):
			"h":
				for i in 7:
					_part(door+front*.33+right*(i-3)*.5+Vector3.UP*2.42,Vector3(.48,.16,1.25),_roof if i%2 else _accent,yaw)
			"c":
				for side in [-1,1]:
					_part(door+right*side*1.55+front*.19+Vector3.UP,Vector3(.45,2.35,.46),wall.darkened(.3),yaw)
			"r":
				_part(door+front*.2+right*.77+Vector3.UP*1.55,Vector3(.38,1.6,.09),_accent,yaw)
				_part(door+front*.25+right*.77+Vector3.UP*1.9,Vector3(.21,.18,.09),_roof,yaw)
			"m":
				for i in 4:
					_part(p+Vector3.UP*(height+.8+i*.39)-right*1.23,Vector3(.91,.4,.94),wall if i%2 else _roof,yaw)
	if church:
		# Portico, rose window and either bell tower, battlements or twin spires.
		_part(door+Vector3.UP*3.32+front*.09,Vector3(1,1,.15),_accent,yaw+PI/4)
		for n in (2 if _act in [2,4] else 1):
			var pylon := p+right*(1.92 if n==0 else -1.92)+front*1.63
			_part(pylon+Vector3.UP*4,Vector3(1.9,5.4,1.9),wall,yaw)
			for side in [-1,1]:
				_part(pylon+right*side*.78+Vector3.UP*7.35,Vector3(.26,1.65,1.36),WOOD,yaw)
			_part(pylon+Vector3.UP*7.33,Vector3(.88,1,.88),_accent,0,"spire")
			_part(pylon+Vector3.UP*8.15,Vector3(2.4,.34,2.4),_roof,yaw)
			if _act==3:
				for x in [-1,1]:
					for z in [-1,1]:
						_part(pylon+Vector3(x,8.56,z),Vector3(.45,.67,.45),wall,yaw)
			else:
				_part(pylon+Vector3.UP*9.5,Vector3(3,2.7,3),_roof,yaw,"spire")
				_part(pylon+Vector3.UP*11,Vector3.ONE*.38,_accent)
	else:
		_part(p+right*1.18+Vector3.UP*(height+1.05),Vector3(.64,2.45,.64),wall.darkened(.38),yaw)
		if (index%2==0 or _act==1) and _zone_id.left(1) in ["f","m"]:
			for j in 5:
				_part(door+front*.62+right*(j-2)*.46+Vector3.UP*2.26,Vector3(.465,.12,1.38),_accent if j%2 else wall.lightened(.4),yaw)

func _centerpiece() -> void:
	var p := _plaza
	_part(p+Vector3.UP*.04,Vector3(11,.06,11),_wall.darkened(.17),0,"round")
	for i in 24:
		var yaw := i*TAU/24
		_part(p+Vector3(sin(yaw)*4.85,.079,cos(yaw)*4.85),Vector3(1.2,.025,.34),_accent,yaw)
	_solid(p+Vector3.UP,Vector3(2.65,2,2.65))
	_part(p+Vector3.UP*.26,Vector3(3.4,.52,3.4),_wall,0,"round")
	if not _zone_id.begins_with("f"):
		Crafts.new().build(_part,_plan.landmark,p,_wall,_roof,_accent)
		return
	match _plan.landmark:
		"well":
			_part(p+Vector3.UP*.52,Vector3(2.89,.14,2.89),Color("4da9ae"),0,"round")
			for s in [-1,1]:
				_part(p+Vector3(s*1.21,1.48,0),Vector3(.23,2.9,.23),WOOD)
			_part(p+Vector3.UP*3.16,Vector3(3.5,1.15,2.2),_roof,PI/2,"roof")
			_part(p+Vector3.UP*2,Vector3(2.6,.22,.22),WOOD)
			_part(p+Vector3.UP*1.42,Vector3(.048,1.25,.048),Color("d1ac73"))
		"kiln":
			_part(p+Vector3.UP*1.1,Vector3(2.74,1.62,2.74),_roof,0,"round")
			for i in 9:
				_part(p+Vector3(sin(i*2.4)*.68,2.13,cos(i*2.4)*.68),Vector3(.7,1.21+(i%4)*.32,.69),LAMP if i%2 else _accent,0,"spire")
		"ice":
			for i in 7:
				_part(p+Vector3(sin(i*2.4)*.71,1.68,cos(i*2.4)*.71),Vector3(.97,2.8+i*.36,.97),_accent.lightened(.09*i),0,"spire")
		"meridian":
			_part(p+Vector3.UP*1.94,Vector3(1.2,3.65,1.2),_wall.darkened(.36),0,"round")
			_part(p+Vector3.UP*3.97,Vector3(2.92,.5,2.92),_accent,0,"round")
			_part(p+Vector3.UP*4.81,Vector3(.46,1.23,.46),_roof,0,"spire")
		"rings":
			_spin = Node3D.new()
			add_child(_spin)
			_spin.position = p+Vector3.UP*2.32
			for j in 3:
				var node := MeshInstance3D.new()
				var band := TorusMesh.new()
				band.inner_radius = .72+.2*j
				band.outer_radius = band.inner_radius+.075
				band.rings = 24
				band.ring_segments = 6
				var mat := StandardMaterial3D.new()
				mat.albedo_color = _accent
				band.material = mat
				node.mesh = band
				node.rotation = Vector3(.36+j*.7,.52*j,.48*j)
				_spin.add_child(node)

func _villager(rng: RandomNumberGenerator, pos: Vector3, route: Array, speaker: int = -1) -> void:
	var actor := Citizen.new()
	add_child(actor)
	var profile := Roster.resident(rng)
	if speaker>=0:
		profile[13] = _plan.colors[2] if speaker!=1 else _plan.colors[1]
		profile[14] = _plan.colors[3]
	var key: String
	var variation := _people.size()+_act*5
	if speaker==3:
		key = Districts.WORKS[_zone_id].key
	else:
		key = Lineages.local_key(_zone_id,speaker,_street_index)
	var sex_key: String
	if speaker<0:
		sex_key = Citizen.CivilianKit.neighbor(_wardrobe.seed,_street_index)
		# Keep consuming the historic RNG above so the first three contacts never change.
		_street_index += 1
		profile = Roster.resident(_wardrobe)
		variation = _wardrobe.randi_range(0,23)
	else:
		sex_key = Citizen.CivilianKit.LOCALS[_zone_id][speaker]
	actor.dress_local(profile,key,variation,sex_key)
	actor.position = pos
	actor.rotation.y = atan2(_plaza.x-pos.x,_plaza.z-pos.z)
	var row := {"actor":actor,"route":route,"index":0,"wait":rng.randf_range(.4,2.8),
		"speed":rng.randf_range(1.12,1.76),"speaker":speaker}
	_people.append(row)
	if speaker>=0:
		actor.name = "Resident%d"%speaker
		# Preserve the first five villages' dialogue IDs for future quest references.
		var locality := str(_act) if _zone_id.begins_with("f") else _zone_id
		actor.set_meta("resident_id","village/%s/%d"%[locality,speaker])
		var label := Label3D.new()
		label.text = line(speaker)[0]
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 26
		label.pixel_size = .009/actor.scale.y
		label.position.y = actor.name_height
		label.modulate = Color("ffe0a1")
		actor.add_child(label)

func _workyard(rng: RandomNumberGenerator) -> void:
	var yard: Dictionary = Districts.WORKS[_zone_id]
	var yaw := deg_to_rad(float(yard.angle))
	var out := Vector3(sin(yaw),0,cos(yaw))
	var side := Vector3(out.z,0,-out.x)
	var post := _plaza+out*8
	var bench := post+out*1.25
	_street(_plaza,post)
	_villager(rng,post,[],3)
	for signum in [-1,1]:
		var end: Vector3 = post+side*(1.6*signum)-out*.4
		_villager(rng,end,[end,end-out*1.3])
		_part(bench+side*(1.18*signum)+Vector3.UP*1.18,Vector3(.13,2.36,.13),WOOD,yaw)
	_part(bench+Vector3.UP*2.38,Vector3(2.86,.16,1.56),_roof,yaw)
	_part(bench+Vector3.UP*2.1+out*.04,Vector3(2.28,.28,.07),_accent,yaw)
	_part(bench+Vector3.UP*.41,Vector3(2.15,.82,.8),WOOD,yaw)
	_part(bench+Vector3.UP*.87,Vector3(2.36,.11,.91),_wall,yaw)
	for i in 3:
		var p := bench+side*((i-1)*.63)+Vector3.UP*.93
		match yard.craft:
			"signals":
				_part(p+Vector3.UP*.36,Vector3(.07,.72,.07),WOOD)
				_part(p+Vector3.UP*(.54+.1*i),Vector3(.39,.26,.39),LAMP,yaw,"round")
			"trees":
				_part(p+Vector3.UP*.14,Vector3(.5,.28,.5),_roof,yaw,"round")
				_part(p+Vector3.UP*.47,Vector3(.49,.53+i*.12,.49),Color("608344"),yaw,"spire")
			"water":
				_part(p+Vector3.UP*.18,Vector3(.57,.36,.57),_wall,yaw,"round")
				_part(p+Vector3.UP*.37,Vector3(.46,.03,.46),Color("458999"),yaw,"round")
			"archive":
				for j in range(i+2):
					_part(p+Vector3.UP*(.06+j*.12),Vector3(.5,.11,.42),_accent if j%2 else _roof,yaw+j*.09)
			"kiln":
				_part(p+Vector3.UP*.21,Vector3(.54,.42,.54),Color("a34d32"),yaw,"round")
				_part(p+Vector3.UP*.46,Vector3(.37,.16,.37),Color("ed9646"),yaw,"round")
			"stores":
				_part(p+Vector3.UP*.29,Vector3(.51,.58,.52),_wall,yaw)
				_part(p+Vector3.UP*.29,Vector3(.54,.1,.55),_accent,yaw)

func build(zone: String, hero: CharacterBody3D, session_seed: int = 0) -> void:
	_hero = hero
	_zone_id = zone
	_plan = PLACES[zone]
	_act = int(zone.right(1))
	_wall = Color(_plan.colors[1])
	_roof = Color(_plan.colors[2])
	_accent = Color(_plan.colors[3])
	_plaza = point(_plan.center)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8017+_act*117+ROUTES.find(zone.left(1))*541
	_part(Vector3(0,-.14,0),Vector3(66,.28,66),Color(_plan.colors[0]))
	# Seed ground detail independently so changes never reshuffle the residents.
	_wardrobe.seed = session_seed ^ rng.seed
	var grit := RandomNumberGenerator.new()
	grit.seed = rng.seed+97
	for i in 340:
		var patch := Vector3(grit.randf_range(-21,21),.003,grit.randf_range(-21,21))
		var width := grit.randf_range(.11,.64)
		_part(patch,Vector3(width,.005,width*.47),Color(_plan.colors[0]).lightened(grit.randf_range(.025,.11)),grit.randf()*TAU,"round")
	_solid(Vector3(0,-.25,0),Vector3(46,.5,46))
	for side in [-1,1]:
		for axis in [Vector3.RIGHT,Vector3.BACK]:
			var along: Vector3 = Vector3(-axis.z,0,axis.x)
			var middle: Vector3 = axis*side*21.5
			var size := Vector3(absf(along.x)*43+.5,2,absf(along.z)*43+.5)
			_solid(middle+Vector3.UP,size)
			_part(middle+Vector3.UP*.62,Vector3(size.x,1.24,size.z),_wall.darkened(.38))
			for j in range(-20,21,2):
				var p: Vector3 = middle+along*j
				_part(p+Vector3.UP*.87,Vector3(.69,1.74,.69),WOOD)
				var height := rng.randf_range(2,6)
				_horizon(p+axis*side*3.3,height,j)
	_street(_plaza,EXIT)
	_street(EXIT,TRANSIT)
	_house(point(_plan.church),0,true)
	var homes: Array = _plan.homes
	for i in homes.size():
		var p := point(homes[i])
		_house(p,i+1,false)
		var outward := (p-_plaza).normalized()
		var corner := _plaza+outward*4.4
		var door := p-outward*2.95
		_villager(rng,corner.lerp(door,rng.randf()),[door,corner])
		if i%2==0:
			var lamp := corner+Vector3(-outward.z,0,outward.x)*1.46+outward*1.8
			_part(lamp+Vector3.UP*1.12,Vector3(.16,2.24,.16),WOOD)
			_part(lamp+Vector3.UP*2.34,Vector3(.38,.52,.38),LAMP)
			_part(lamp+Vector3.UP*2.74,Vector3(.75,.35,.75),_roof,0,"spire")
	_centerpiece()
	for i in 3:
		var angle := TAU*i/3+_act*.47
		var dir := Vector3(sin(angle),0,cos(angle))
		var tangent := Vector3(-dir.z,0,dir.x)
		if Lineages.local_key(zone,i,0)=="tharun":
			# Full-size surveyor clear of the stalls and both circular patrols.
			var post := _plaza+SURVEYOR_OFFSET
			_villager(rng,post,[],i)
			for side in [-1,1]:
				var pole: Vector3 = post+Vector3(side*2.2,0,-.72)
				_part(pole+Vector3.UP*2.6,Vector3(.23,5.2,.23),WOOD)
				for tick in 10:
					_part(pole+Vector3.UP*(tick*.5+.46),Vector3(.32,.08,.32),_accent)
			continue
		var place := _plaza+dir*3.42
		_villager(rng,place,[],i)
		_villager(rng,place+tangent*1.25,[place+tangent*1.25,place+tangent*1.25+dir*.55])
		# A striped counter facing the center of the square.
		var table := place+dir*.92
		_part(table+Vector3.UP*.44,Vector3(1.93,.88,.62),WOOD,angle)
		for j in 5:
			_part(table+tangent*(j-2)*.36+Vector3.UP,Vector3(.32,.24,.51),_accent if j%2 else _roof,angle)
	for i in 2:
		var loop: Array[Vector3] = []
		for j in 12:
			var a := TAU*j/12.0+PI*i
			loop.append(_plaza+Vector3(sin(a),0,cos(a))*5.3)
		if i==1:
			loop.reverse()
		_villager(rng,loop[0],loop)
	_workyard(rng)
	_batch()
	signpost(self,EXIT,"Regresar al camino")
	signpost(self,TRANSIT,"Piedra de viaje rápido · E")
	var ring:=MeshInstance3D.new()
	var torus:=TorusMesh.new()
	torus.inner_radius=.9
	torus.outer_radius=1.08
	var glow:=StandardMaterial3D.new()
	glow.albedo_color=Color("#61daef")
	glow.emission_enabled=true
	glow.emission=glow.albedo_color
	glow.emission_energy_multiplier = 1.85
	torus.material=glow
	ring.mesh=torus
	ring.position=TRANSIT+Vector3(0,.13,0)
	add_child(ring)
	var obelisk:=MeshInstance3D.new()
	var crystal:=PrismMesh.new()
	crystal.size=Vector3(.65,1.6,.65)
	crystal.material=glow
	obelisk.mesh=crystal
	obelisk.position=TRANSIT+Vector3(0,1.,0)
	add_child(obelisk)
	signpost(self,point(_plan.church).move_toward(_plaza,4.1),"Iglesia de "+str(_plan.name))

func caption() -> String:
	return str(_plan.name)+" · "+str(_plan.square)

func history() -> String:
	var yard: Dictionary = Districts.WORKS[_zone_id]
	return _plan.memory+"\n"+str(yard.name)+" · "+str(yard.person)

func roads() -> String:
	var rows := PackedStringArray()
	for prefix in ROUTES:
		var id: String = prefix+str(_act)
		if id!=_zone_id:
			rows.append("%s  ·  %s"%[World.display_name(id),PLACES[id].name])
	return "\n".join(rows)

func contact() -> int:
	var local: Vector3 = to_local(_hero.global_position)
	if local.distance_to(EXIT)<2.6:
		return -2
	var best := 2.35
	var found := -1
	for row in _people:
		if row.speaker<0:
			continue
		var distance := local.distance_to(row.actor.position)
		if distance<best:
			best = distance
			found = row.speaker
	return found

func line(index: int) -> Array:
	if index==3:
		var yard: Dictionary = Districts.WORKS[_zone_id]
		return [yard.person,yard.line,Lineages.LOOKS[yard.key].name,Lineages.NOTES[yard.key]]
	var row: Array = _plan.locals[index]
	var key := Lineages.local_key(_zone_id,index,0)
	return [row[0],row[1],Lineages.description(_zone_id,index),Lineages.NOTES[key]]

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_hero) or _hero.inventory_open or not _hero.health.alive():
		return
	# Safe walk: no casting, restorative ticks or interaction with the frozen field.
	var axis: Vector2 = _hero.movement_input() if _hero.has_method("movement_input") else Input.get_vector("move_left","move_right","move_forward","move_backward")
	var direction := Vector3(axis.x,0,axis.y)
	var run: bool = _hero.action_down("run") if _hero.has_method("action_down") else Input.is_action_pressed("run")
	_hero.velocity = direction*(6.0 if run else 4.0)
	_hero.move_and_slide()
	if direction.length_squared()>.01:
		_hero.visual.rotation.y = lerp_angle(_hero.visual.rotation.y,atan2(axis.x,axis.y),minf(1,delta*14))
		_hero.visual.play("run" if run else "walk")
	else:
		_hero.visual.play("idle")

func _process(delta: float) -> void:
	_time += delta
	if _spin!=null:
		_spin.rotation.y = _time*.58
		_spin.rotation.x = sin(_time*.78)*.32
	var local: Vector3 = to_local(_hero.global_position)
	for row in _people:
		var actor: Citizen = row.actor
		var face := local-actor.position
		var near := face.length_squared()<5.6
		actor.walking = 0.0
		if not near and not row.route.is_empty():
			row.wait -= delta
			if row.wait<=0:
				var goal: Vector3 = row.route[row.index]
				face = goal-actor.position
				actor.position = actor.position.move_toward(goal,row.speed*delta)
				actor.walking = row.speed
				if actor.position.is_equal_approx(goal):
					row.index = (row.index+1)%row.route.size()
					row.wait = 1.8 if row.route.size()==2 else .05
			else:
				face = _plaza-actor.position
		elif not near:
			face = Vector3(-actor.position.z+_plaza.z,0,actor.position.x-_plaza.x)
		actor.speaking = row.speaker>=0 and sin(_time*2.2+row.speaker)>.1
		actor.listening = not actor.speaking and row.wait>0
		if face.length_squared()>.01:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(face.x,face.z),minf(1,delta*6))

class Dialogue extends CanvasLayer:
	const Style = preload("res://scripts/ui/obsidian/menu.gd")
	var panel: PanelContainer
	var _content: VBoxContainer
	var _close_button: Button

	func _ready() -> void:
		layer = 15
		process_mode = Node.PROCESS_MODE_ALWAYS
		panel = Style.panel(self)
		get_viewport().size_changed.connect(_fit_dialogue)
		_fit_dialogue()
		_content = Style.stack(panel,"Voces de la plaza","Esc · Despedirse","")
		panel.hide()

	func prepare(place: String, row: Array, memory: String, paths: String) -> void:
		for child in _content.get_children():
			_content.remove_child(child)
			child.queue_free()
		var section := Style.section(_content,place)
		Style.label(section,row[0],Style.ACCENT,24)
		if row.size()>2:
			Style.label(section,"Linaje · "+str(row[2]),Style.INK,16)
		Style.speech(section,row[1])
		if row.size()>3:
			var note := Style.label(section,row[3],Style.INK,16)
			note.hide()
			Style.button(section,"Sobre este linaje",func(): note.visible = not note.visible)
		Style.label(section,"Memoria del pueblo",Style.ACCENT,18)
		Style.label(section,memory,Style.INK,16)
		Style.label(section,"Otros caminos del acto",Style.ACCENT,18)
		Style.label(section,paths,Style.INK,16)
		_close_button = Style.button(section,"Despedirse",panel.hide)
		Style.Jade.action(_close_button)
		_focus_latest.call_deferred()

	# Rebuilding a conversation can detach the previous button before the
	# deferred call executes. Focus only the current, visible control.
	func _focus_latest() -> void:
		if is_instance_valid(_close_button) and _close_button.is_inside_tree() and panel.visible:
			_close_button.grab_focus()

	func _fit_dialogue() -> void:
		Style.fit_dialogue(panel)

	func toggle() -> void:
		panel.visible = not panel.visible
