extends Node3D
signal pins_changed
## Only this view owns the actors. The travel journal stores strings, never nodes.
const Plan = preload("res://scripts/roadside_c/planner.gd")
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Library = preload("res://assets/edran_landscapes_c/roadside.glb")
const Surface = preload("res://scripts/landscapes_c/scenic.gdshader")
# Authored speaking roles are independent of the randomly dyed garments.
const WOMEN := [
	"Rastreadora","Copista","Sepulturera","Pastora","Aldeana","Cerera","Barquera",
	"Remera","Picapedrera","Escribana","Aguadora","Cetrera","Posadera","Astrónoma",
	"Peregrina del sol","Recolectora","Boticaria","Traductora","Archivera","Montañesa",
	"Porteadora","Geóloga","Cartógrafa","Abanderada","Talladora","Guardiana de sala",
	"Carpintera","Forjadora","Pulidora","Deshollinadora","Panadera","Cuidadora",
	"Vendedora ambulante","Investigadora","Alabardera","Notaria","Encuadernadora",
	"Fogonera","Maestra de moldes","Vidriera","Sacristana","Farera","Maestra de cantera",
	"Mediadora","Escultora","Marinera","Observadora de aves","Jefa de extracción",
	"Lamparera","Mensajera","Cantera","Arriera","Cocinera"
]
const MODELS := {
	"reparar":["broken","mended"],"rescate":["cage","opened"],"encender":["ember","fire"],
	"señal":["mast","signal"],"recoger":["case",""],"indicio":["stone","stone"]
}
const VERBS := {"reparar":"Reparar","rescate":"Liberar","encender":"Encender","señal":"Izar",
	"recoger":"Recoger","indicio":"Examinar","guardia":"Despejar el campamento"}
const RANGE_M := 2.5
static var _meshes := {}
static var _surface: ShaderMaterial
var _layout: Dictionary
var _size: float
var _offset: Vector3
var _hero: Node3D
var _remaining: Callable
var _book := {}
var _tracking := ""
var _offers: Array = []
var _stops: Array = []
var _guests: Array[Dictionary] = []
var _marker: Label3D
var _route := {}
var _beat := 0.0
var _check := 0.0

static func _warm() -> void:
	if not _meshes.is_empty(): return
	var root := Library.instantiate()
	for child in root.find_children("*","MeshInstance3D",true,false):
		_meshes[str(child.name)] = (child as MeshInstance3D).mesh
	root.free()
	_surface = ShaderMaterial.new()
	_surface.shader = Surface

func _at(p: Vector2i) -> Vector3:
	return _offset+Vector3(p.x+.5,0,p.y+.5)*_size

func _model(key: String, point: Vector3, yaw: float = 0.0) -> MeshInstance3D:
	var prop := MeshInstance3D.new()
	prop.mesh = _meshes[key]
	prop.material_override = _surface
	prop.position = point
	prop.rotation.y = yaw
	prop.visibility_range_end = 74.0
	add_child(prop)
	return prop

func _sign() -> Label3D:
	var label := Label3D.new()
	label.font_size = 31
	label.outline_size = 8
	label.outline_modulate = Color("#081611")
	label.pixel_size = .011
	label.modulate = Color("#ffe0a0")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.hide()
	add_child(label)
	return label

func setup(layout: Dictionary, size: float, top: float, roads: Dictionary,
		used: Dictionary, members: Array, creatures: Dictionary, variation: int) -> void:
	_layout = layout
	_size = size
	_offset = Vector3(-layout.width*.5,0,-layout.height*.5)*size
	var result := Plan.plan(layout,members,roads,used,creatures,variation)
	used.merge(result.marks)
	_warm()
	for row in result.sites:
		var face: Vector2i = row[2]
		var p := _at(row[1])+Vector3.UP*(top-.06)
		p += Vector3(face.x,0,face.y)*maxf(0.0,size*.5-2.85)
		var prop := _model(row[0],p,atan2(float(face.x),float(face.y)))
		prop.scale = Vector3.ONE * minf(1.0,size/6.0)
	_offers = result.offers
	_stops = result.neutral
	_marker = _sign()
	_marker.modulate = Color("#9fffd1")
	_marker.font_size = 25
	_tracking = "track/"+str(layout.zoneId)
	set_process(false)

func bind_session(hero: Node3D, journal: Dictionary, remaining: Callable) -> void:
	_hero = hero
	_book = journal
	_remaining = remaining
	for offer in _offers:
		if offer.has("npc"): continue
		var actor := Citizen.new()
		add_child(actor)
		actor.dress(offer.profile,"traveler","f" if offer.story[1] in WOMEN else "m")
		actor.position = _at(offer.home)+Vector3(1.08,0,-.72)
		actor.rotation.y = -.58
		offer.npc = actor
		offer.label = _sign()
		offer.label.position = actor.position+Vector3.UP*2.65
		offer.target = _sign()
		offer.target.position = _at(offer.goal)+Vector3.UP*3.05
		offer.left = offer.guards.size()
		_refresh_prop(offer)
	if _guests.is_empty(): _pitch_tents()
	_follow()
	set_process(true)
	_process(.5)

func _pitch_tents() -> void:
	# The 4.4 m tent and the hearth fit in a single reserved 6 or 9 m cell.
	for stop in _stops:
		var home := _at(stop.home)
		var scale_factor := minf(_size/6.0,1.3)
		var tent := _model("camp",home+Vector3.FORWARD*1.45*scale_factor)
		tent.scale = Vector3.ONE*.59*scale_factor
		var fire := _model("fire",home+Vector3.BACK*1.04*scale_factor)
		fire.scale = Vector3.ONE*.68*scale_factor
		for seat in 2:
			var person := Citizen.new()
			add_child(person)
			var role: String = Plan.Wayfarers.FIRES[stop.kind][seat+1][0]
			person.dress(stop.profiles[seat],"traveler","f" if role in WOMEN else "m")
			var side := -1.0 if seat == 0 else 1.0
			person.position = home+Vector3(1.75*side,0,.91)*scale_factor
			person.rotation.y = -side*1.3
			var label := _sign()
			label.position = person.position+Vector3.UP*2.5
			label.modulate = Color("#a2eed1")
			var chat := Plan.Wayfarers.conversation(_layout.zoneId,stop,seat)
			chat.meters = roundi(float(stop.steps)*_size)
			_guests.append({"npc":person,"label":label,"chat":chat})

func _nearest_guest(pos: Vector3) -> int:
	var best := RANGE_M*RANGE_M
	var selected := -1
	for i in _guests.size():
		var distance := pos.distance_squared_to(_guests[i].npc.position)
		if distance <= best:
			best = distance
			selected = i
	return selected

func _state(offer: Dictionary) -> String:
	return _book.get(offer.story[0],"new")

func _refresh_prop(offer: Dictionary) -> void:
	var kind: String = offer.story[2]
	if not MODELS.has(kind): return
	var key: String = MODELS[kind][int(_state(offer) in ["return","done"])]
	if offer.has("prop"):
		offer.prop.queue_free()
		offer.erase("prop")
	if key!="":
		offer.prop = _model(key,_at(offer.goal),-.26)

func _follow() -> void:
	_marker.hide()
	_route = {}
	for offer in _offers:
		if _book.get(_tracking,"") != offer.story[0]: continue
		var destination: Vector2i = offer.home if _state(offer)=="return" else offer.goal
		_route = Plan.flood(_layout,destination)
		break

## Permanent landmarks only. No quest endpoints or journal state.
func meeting_places() -> Array[Vector2i]:
	var places: Array[Vector2i] = []
	for stop in _stops:
		places.append(stop.home)
	for offer in _offers:
		places.append(offer.home)
	return places

func pins() -> Array:
	var list := []
	for stop in _stops: list.append({"cell":stop.home,"kind":"camp"})
	for offer in _offers:
		var phase := _state(offer)
		if phase == "done": continue
		list.append({"cell":offer.home,"kind":"return" if phase=="return" else "talk"})
		if phase=="active" and _book.get(_tracking,"")==offer.story[0]:
			list.append({"cell":offer.goal,"kind":"goal"})
	return list

func attach_map(map: Control) -> void:
	if not is_instance_valid(map): return
	map.set("travelers",pins)
	if not pins_changed.is_connected(map.queue_redraw):
		pins_changed.connect(map.queue_redraw)
	map.queue_redraw()

func _advance(offer: Dictionary, phase: String) -> void:
	_book[offer.story[0]] = phase
	var current: String = _book.get(_tracking,"")
	if phase=="active" or current.is_empty():
		_book[_tracking] = offer.story[0]
	if phase=="done" and current==offer.story[0]:
		_book.erase(_tracking)
		for other in _offers:
			if _state(other) in ["active","return"]:
				_book[_tracking] = other.story[0]
				break
	if phase=="return": _refresh_prop(offer)
	_follow()
	pins_changed.emit()
	_beat = 0.0
	_check = 0.0

func _poll(offer: Dictionary) -> void:
	if offer.guards.is_empty() or not _remaining.is_valid(): return
	offer.left = _remaining.call(offer.guards)
	if offer.left == 0:
		_advance(offer,"return")

func _position() -> Vector3:
	var pos := to_local(_hero.global_position)
	pos.y = 0
	return pos

func _near(pos: Vector3, point: Vector3) -> bool:
	return pos.distance_squared_to(point)<=RANGE_M*RANGE_M

func contact() -> Dictionary:
	if not is_instance_valid(_hero) or not is_inside_tree(): return {}
	var pos := _position()
	for i in _offers.size():
		var offer: Dictionary = _offers[i]
		if _near(pos,offer.npc.position):
			return {"index":i,"goal":false,"text":"Hablar · "+offer.story[1]}
		if _state(offer)=="active" and offer.guards.is_empty() and _near(pos,_at(offer.goal)):
			return {"index":i,"goal":true,"text":VERBS[offer.story[2]]+" · "+offer.story[4]}
	var guest := _nearest_guest(pos)
	if guest >= 0:
		return {"guest":guest,"text":"Hablar · "+_guests[guest].chat.speaker}
	return {}

## Re-check range and state when confirming a conversation. No loot, quest
## receipts or inventory writes. Following another request keeps the first.
func choose(index: int, phase: String) -> bool:
	var hit := contact()
	if not hit.has("index") or hit.index!=index or hit.goal: return false
	var offer: Dictionary = _offers[index]
	if _state(offer)!=phase or phase=="done": return false
	_advance(offer,"done" if phase=="return" else "active")
	if phase!="return": _poll(offer)
	return true

func interact() -> Dictionary:
	var hit := contact()
	if hit.is_empty(): return {}
	if hit.has("guest"): return _guests[hit.guest].chat.duplicate()
	var offer: Dictionary = _offers[hit.index]
	if hit.goal:
		_advance(offer,"return")
		return {"message":"Objetivo cumplido · Volvé con "+offer.story[1]}
	if _state(offer)=="active": _poll(offer)
	var row: Array = offer.story
	var phase := _state(offer)
	var task: String = VERBS[row[2]]+" · "+row[4]
	if phase=="active" and not offer.guards.is_empty():
		task += " · Quedan %d"%offer.left
	return {"title":row[0],"speaker":row[1],"phase":phase,"task":task,
		"text":row[5] if phase in ["return","done"] else row[3],
		"confirm":choose.bind(hit.index,phase)}

func _guide(pos: Vector3, offer: Dictionary, returning: bool) -> void:
	var cell := Vector2i(floori((pos.x-_offset.x)/_size),floori((pos.z-_offset.z)/_size))
	if not _route.has(cell): return
	var target: Vector3 = offer.npc.position if returning else _at(offer.goal)
	var steps: int = _route[cell]
	var aim := target
	for step in Plan.Paths.STEPS:
		var next: Vector2i = cell+step
		if steps>0 and _route.get(next,-1)==steps-1:
			aim = _at(next)
			break
	if _near(pos,target) and (returning or offer.guards.is_empty()): return
	var caption: String = "Volvé · "+offer.story[1] if returning else VERBS[offer.story[2]]
	if not returning and not offer.guards.is_empty():
		caption += " · %d"%offer.left
	var meters := pos.distance_to(aim)+maxi(0,steps-1)*_size
	_marker.text = caption + ("   ·   %d m"%ceili(meters) if meters>3 else "")
	_marker.position = pos+pos.direction_to(aim)*2.65+Vector3.UP*1.25
	_marker.show()

func _process(delta: float) -> void:
	_beat -= delta
	_check -= delta
	if _beat>0 or not is_instance_valid(_hero): return
	_beat = .09
	var pos := _position()
	_marker.hide()
	var closest := _nearest_guest(pos)
	for i in _guests.size():
		var visitor: Dictionary = _guests[i]
		visitor.npc.speaking = i == closest
		visitor.npc.listening = closest >= 0 and (i ^ 1) == closest
		visitor.label.visible = pos.distance_squared_to(visitor.npc.position)<144.0
		visitor.label.text = ("E · " if closest == i else "")+visitor.chat.speaker
	for offer in _offers:
		if _check<=0 and _state(offer)=="active": _poll(offer)
		var phase := _state(offer)
		var near := _near(pos,offer.npc.position)
		offer.npc.speaking = near
		offer.label.visible = pos.distance_squared_to(offer.npc.position)<196.0
		var status: String = {"new":"!","return":"✓","active":"…","done":"·"}[phase]
		offer.label.text = ("E · " if near else status+"  ")+offer.story[1]
		offer.target.visible = phase=="active" and pos.distance_squared_to(_at(offer.goal))<144.0
		var prompt: bool = offer.guards.is_empty() and _near(pos,_at(offer.goal))
		offer.target.text = ("E · " if prompt else "")+offer.story[4]
		if _book.get(_tracking,"")==offer.story[0]:
			_guide(pos,offer,phase=="return")
	if _check<=0: _check = .5
