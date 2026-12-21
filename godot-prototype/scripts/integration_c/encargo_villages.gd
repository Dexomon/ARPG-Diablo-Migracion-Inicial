extends Node3D
## A visit is an annex of the current field. No new world IDs or map unlocks.
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
# Settlement, landmark, earth, wall, roof, accent, plaza, church, homes, residents.
const PLACES := {
	"f0":["Saucebruma","Plaza del Aljibe","526542","b69468","44684c","d3ad58",[-2,0],[-3,-13],
		[[-14,-8],[-15,2],[-11,12],[9,-11],[13,-1],[10,10]],[
		["Lina, aguadora","El pozo canta cuando las raíces beben. Escuchalo al anochecer."],
		["Roel, cestero","Marcaba con cintas el sendero del sauce. Esta mañana faltaban tres."],
		["Ema, sacristana","Las campanas llaman a la plaza cuando alguien vuelve del bosque."]]],
	"f1":["Calderroja","Lonja de los Hornos","604434","ae6645","583b34","f78b37",[3,-2],[15,-7],
		[[-14,-12],[-5,-13],[5,-14],[-10,-3],[-10,6],[14,4],[11,13]],[
		["Dara, fundidora","La fragua calienta la plaza entera. Acá nadie cena a solas."],
		["Nilo, carretero","En la última caravana llegó un carro vacío con los ejes aún calientes."],
		["Bel, campanero","El bronce de esta iglesia viene de herramientas que ya no tenían arreglo."]]],
	"f2":["Nevaclara","Patio de las Agujas","a5b5be","807575","d8e7e7","56b8cc",[0,2],[-13,-5],
		[[-14,6],[-11,15],[-3,-12],[6,-10],[14,-4],[15,6],[11,14]],[
		["Inés, vidriera","Las agujas azules no se derriten. Nacen de nuevo después de cada tormenta."],
		["Udo, rastreador","Ayer vi huellas sobre el lago. Llegaban al centro y ahí se terminaban."],
		["Sol, farolera","Dejamos una lámpara junto a cada casa para guiar a los viajeros."]]],
	"f3":["Broncealto","Foro del Meridiano","666153","b5a280","396365","d5a149",[-3,-3],[-12,-13],
		[[-16,-2],[-16,7],[-9,13],[0,-15],[10,-15],[10,-6],[11,3],[11,12]],[
		["Ciro, relojero","Cuando la sombra toca la raya de cobre abren los puestos del mercado."],
		["Alba, escribana","Alguien arrancó del registro los nombres de toda una calle."],
		["Teo, centinela","Antes hacíamos la ronda por arriba. Hoy cuidamos las puertas a pie."]]],
	"f4":["Veloquieto","Atrio de las Órbitas","443950","82748e","363148","85dcbb",[1,-1],[8,-14],
		[[-6,-14],[-15,-5],[-13,5],[-8,14],[15,-5],[13,5],[8,14]],[
		["Ada, astrónoma","El aro de cobre sigue una estrella que ya no se ve desde aquí."],
		["Silo, lapidario","Si oís tu nombre en el cristal, esperá a que lo repita otra voz."],
		["Nara, cantora","La iglesia tiene dos coros. Uno canta y el otro escucha cómo responde el valle."]]]
}
const EXIT := Vector3(0,0,19)
const SPAWN := Vector3(0,.1,16)
const WOOD := Color("513627")
const LAMP := Color("ffca6c")
var _groups := {}
var _people: Array[Dictionary] = []
var _plaza: Vector3
var _plan: Array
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

func _part(at: Vector3, size: Vector3, tint: Color, yaw: float = 0.0, shape: String = "box") -> void:
	if not _groups.has(shape):
		_groups[shape] = []
	_groups[shape].append([Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(size),at),tint])

func _batch() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .86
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
		batch.mesh = mesh
		batch.instance_count = _groups[key].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,_groups[key][i][0])
			batch.set_instance_color(i,_groups[key][i][1])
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
	if _act==4 and not church:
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
		if index%2==0 or _act==1:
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
	match _act:
		0:
			_part(p+Vector3.UP*.52,Vector3(2.89,.14,2.89),Color("4da9ae"),0,"round")
			for s in [-1,1]:
				_part(p+Vector3(s*1.21,1.48,0),Vector3(.23,2.9,.23),WOOD)
			_part(p+Vector3.UP*3.16,Vector3(3.5,1.15,2.2),_roof,PI/2,"roof")
			_part(p+Vector3.UP*2,Vector3(2.6,.22,.22),WOOD)
			_part(p+Vector3.UP*1.42,Vector3(.048,1.25,.048),Color("d1ac73"))
		1:
			_part(p+Vector3.UP*1.1,Vector3(2.74,1.62,2.74),_roof,0,"round")
			for i in 9:
				_part(p+Vector3(sin(i*2.4)*.68,2.13,cos(i*2.4)*.68),Vector3(.7,1.21+(i%4)*.32,.69),LAMP if i%2 else _accent,0,"spire")
		2:
			for i in 7:
				_part(p+Vector3(sin(i*2.4)*.71,1.68,cos(i*2.4)*.71),Vector3(.97,2.8+i*.36,.97),_accent.lightened(.09*i),0,"spire")
		3:
			_part(p+Vector3.UP*1.94,Vector3(1.2,3.65,1.2),_wall.darkened(.36),0,"round")
			_part(p+Vector3.UP*3.97,Vector3(2.92,.5,2.92),_accent,0,"round")
			_part(p+Vector3.UP*4.81,Vector3(.46,1.23,.46),_roof,0,"spire")
		4:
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
	actor.dress(Roster.resident(rng))
	actor.position = pos
	actor.rotation.y = atan2(_plaza.x-pos.x,_plaza.z-pos.z)
	var row := {"actor":actor,"route":route,"index":0,"wait":rng.randf_range(.4,2.8),
		"speed":rng.randf_range(1.12,1.76),"speaker":speaker}
	_people.append(row)
	if speaker>=0:
		actor.name = "Resident%d"%speaker
		actor.set_meta("resident_id","village/%d/%d"%[_act,speaker])
		var label := Label3D.new()
		label.text = _plan[9][speaker][0]
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 26
		label.pixel_size = .009
		label.position.y = 2.4
		label.modulate = Color("ffe0a1")
		actor.add_child(label)

func build(zone: String, hero: CharacterBody3D) -> void:
	_hero = hero
	_plan = PLACES[zone]
	_act = int(zone.right(1))
	_wall = Color(_plan[3])
	_roof = Color(_plan[4])
	_accent = Color(_plan[5])
	_plaza = point(_plan[6])
	var rng := RandomNumberGenerator.new()
	rng.seed = 8017+_act*117
	_part(Vector3(0,-.14,0),Vector3(66,.28,66),Color(_plan[2]))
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
				_part(p+axis*side*2.7+Vector3.UP*height*.4,Vector3(3,height,3),_roof.darkened(rng.randf()*.33),0,"spire")
	_street(_plaza,EXIT)
	_house(point(_plan[7]),0,true)
	var homes: Array = _plan[8]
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
			var a := TAU*j/12.0
			loop.append(_plaza+Vector3(sin(a),0,cos(a))*5.3)
		if i==1:
			loop.reverse()
		_villager(rng,loop[0],loop)
	_batch()
	signpost(self,EXIT,"Regresar al camino")
	signpost(self,point(_plan[7]).move_toward(_plaza,4.1),"Iglesia de "+str(_plan[0]))

func caption() -> String:
	return str(_plan[0])+" · "+str(_plan[1])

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
	return _plan[9][index]

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_hero) or _hero.inventory_open or not _hero.health.alive():
		return
	# Safe walk: no casting, restorative ticks or interaction with the frozen field.
	var axis := Input.get_vector("move_left","move_right","move_forward","move_backward")
	var direction := Vector3(axis.x,0,axis.y)
	var run := Input.is_action_pressed("run")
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

	func _ready() -> void:
		layer = 15
		process_mode = Node.PROCESS_MODE_ALWAYS
		panel = Style.panel(self)
		_content = Style.stack(panel,"Voces de la plaza","Esc · Despedirse","")
		panel.hide()

	func prepare(place: String, row: Array) -> void:
		for child in _content.get_children():
			_content.remove_child(child)
			child.queue_free()
		var section := Style.section(_content,place)
		Style.label(section,row[0],Style.ACCENT,24)
		Style.label(section,"«%s»"%row[1],Style.INK,20)
		var button := Style.button(section,"Despedirse",panel.hide)
		button.grab_focus.call_deferred()

	func toggle() -> void:
		panel.visible = not panel.visible
