extends Node3D
const TradeSign = preload("res://scripts/ui/obsidian/trade_sign.gd")
## A single visit owns all meshes. No gameplay bodies, progress or commands.
const TownLife = preload("res://scripts/towns_c/town_life.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
const Kit = preload("res://scripts/presentation_v2/v2_hub_art_five_acts/kit.gd")
const Portraits = preload("res://scripts/presentation_v2/npc_portraits/portrait_catalog.gd")
const SIGNS := "res://assets/edran_hub_identity_v2/"
const DESCRIPTIONS := {
	"herrero-equipment":"Fabricar, mejorar o desmontar piezas",
	"mercader-shop":"Examinar ofertas y comparar el equipo",
	"joyero-gems":"Gestionar engarces y gemas",
	"tablon-quests":"Consultar los contratos de esta expedición",
	"mapa-routes":"Consultar el mapa de la región",
	"cube":"Consultar poderes, conjuntos y recetas",
	"stash":"Mover equipo entre mochila y alijo"
}
const TIMBER := Color("#563733")
const METAL := Color("#cfa577")
var cards := {}
var _rings := {}
var _selected := ""
var _palette := {}

func install(view: View, directory: Directory) -> void:
	var old := view.get_node_or_null("ExpeditionPosts")
	if old != null:
		view.remove_child(old)
		old.queue_free()
	name = "ExpeditionPosts"
	view.add_child(self)
	_build(view, directory)

func _build(view: View, directory: Directory) -> void:
	var zone: String = view.context().zoneId
	view.paint_service_paths(directory.destinations,directory.reserved)
	var kit := Kit.kit(zone)
	var trim := Color(kit.get("accent","#dcba8d"))
	var base := Color(kit.get("base","#526762"))
	var portraits := Portraits.new()
	var signs := {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SIGNS+"manifest.json"))
	if data is Dictionary and data.get("schema") == "edran-hub-art-1":
		for row in data.rows:
			signs[row.id] = row
	for id in directory.posts:
		var post: Dictionary = directory.posts[id]
		var point: Vector2i = directory.destinations[id].cell
		var rect: Rect2i = post.footprint
		var side := 1 if rect.position.y > point.y else -1
		var anchor := view.tile_center(point)
		var pos := view.tile_center(point + Vector2i(0,side))
		var stall := Node3D.new()
		stall.name = id
		stall.position = pos
		add_child(stall)
		var sign_row: Dictionary = signs.get(post.artId,{})
		var accent := Color(sign_row.get("light",trim.to_html()))
		if not sign_row.is_empty() and sign_row.serviceId == id:
			_sign(stall,SIGNS+str(sign_row.sign))
		if id == "mapa-routes":
			# The wayfinding landmark sits in the back of its approved 3x3 pad.
			var landmark := Kit.build(zone,{"decorativeApproved":true,
				"position":Vector3(0,0,side*view.tile_size),"footprint":Vector2.ONE*view.tile_size})
			if landmark != null:
				stall.add_child(landmark)
		_counter(stall,id,base,accent,side)
		if view.scenery_enabled:
			Landscape.dress_post(stall,zone,side,rect,view.tile_size)
		_marker(anchor, str(directory.destinations[id].label), id, trim)
		var card := {"title":directory.destinations[id].label,"detail":DESCRIPTIONS[id],"icon":null}
		if not post.npcId.is_empty():
			Citizen.fixed(stall,post.npcId,Vector3(0,.08,0),PI if side>0 else 0.0)
			var portrait := portraits.resolve(post.npcId,true)
			if not portrait.is_empty():
				card.icon = portrait.texture
				card.title = portrait.name
		cards[id] = card
	var life := TownLife.new()
	life.name = "StreetLife"
	add_child(life)
	life.populate(Streets.hub_routes(view,directory))
	select(directory.current)

func _sign(stall: Node3D, path: String) -> void:
	if not ResourceLoader.exists(path,"Texture2D"):
		return
	var banner := Sprite3D.new()
	banner.texture = load(path) as Texture2D
	banner.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	banner.pixel_size = 0.027
	banner.position = Vector3(-1.72,2.45,0)
	banner.visibility_range_end = 35.0
	stall.add_child(banner)
	_box(stall,Vector3(-1.72,1.15,0),Vector3(.11,2.3,.11),TIMBER)

func _marker(anchor: Vector3, caption: String, id: String, trim: Color) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = Directory.CONTACT_DISTANCE - .12
	ring.outer_radius = Directory.CONTACT_DISTANCE
	ring.rings = 32
	ring.ring_segments = 6
	var target := _part(self,ring,anchor+Vector3.UP*.08,trim,true)
	var label := Label3D.new()
	label.text = caption
	label.position = anchor + Vector3(0,2.85,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = .014
	label.font_size = 35
	label.outline_size = 9
	label.visibility_range_end = 35.0
	add_child(label)
	TradeSign.attach(self,id,label.position,1.48)
	_rings[id] = {"target":target, "label":label, "caption":caption, "trim":trim}

func select(id: String) -> void:
	if id == _selected:
		return
	_selected = id
	for key in _rings:
		var info: Dictionary = _rings[key]
		var selected: bool = key == id
		info.label.text = ("◆  " if selected else "") + str(info.caption)
		info.label.modulate = Color("#ffe8aa") if selected else Color("#f0e9d7")
		info.target.material_override = _material(Color("#ffe39b") if selected else info.trim,true)

func _counter(parent: Node3D, id: String, base: Color, accent: Color, side: int) -> void:
	_box(parent,Vector3(0,.04,0),Vector3(4.7,.08,4.7),base.darkened(.42))
	_box(parent,Vector3(0,.4,-side*1.25),Vector3(2.7,.67,.8),TIMBER)
	_box(parent,Vector3(0,.79,-side*1.25),Vector3(2.9,.13,.94),METAL)
	if id == "stash":
		_box(parent,Vector3(0,1.02,-side*1.25),Vector3(2.65,.36,.8),base)
		for x in [-.95,0.0,.95]:
			_box(parent,Vector3(x,.67,-side*1.25),Vector3(.11,1.10,.87),METAL)
		return
	if id == "cube":
		var relic := _box(parent,Vector3(0,1.62,-side*1.25),Vector3.ONE*.72,Color("#77d3ce"),true)
		relic.rotation = Vector3(.6,.72,.35)
		return
	if id == "tablon-quests":
		_box(parent,Vector3(1.63,1.12,.1),Vector3(1.32,2.1,.16),TIMBER)
		for i in range(3):
			_box(parent,Vector3(1.29+i*.35,1.38+(i%2)*.24,.1-side*.1),Vector3(.31,.52,.05),METAL)
	elif id == "joyero-gems":
		for i in range(3):
			var jewel := _box(parent,Vector3(-.4+i*.4,1.08,-side*1.25),Vector3.ONE*.24,
				[Color("#9ddcd3"),Color("#bf77cf"),Color("#de9052")][i],true)
			jewel.rotation.z = PI*.25
	elif id == "herrero-equipment":
		_box(parent,Vector3(1.68,.7,0),Vector3(.94,1.25,1.4),Color("#413944"))
		_box(parent,Vector3(1.68,1.34,0),Vector3(.69,.1,1.13),Color("#ff8639"),true)
	elif id == "mercader-shop":
		for x in [-1.36,1.36]:
			_box(parent,Vector3(x,1.27,0),Vector3(.1,2.5,.1),TIMBER)
		for i in range(5):
			_box(parent,Vector3(-1.32+i*.66,2.55,0),Vector3(.66,.17,1.45),base if i%2 else METAL)
	else:
		_box(parent,Vector3(0,.89,-side*1.25),Vector3(1.4,.03,.68),Color("#ead6a3"))

func _material(tint: Color, glow: bool) -> StandardMaterial3D:
	var key := tint.to_html() + str(glow)
	if not _palette.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = .85
		mat.emission_enabled = glow
		mat.emission = tint
		_palette[key] = mat
	return _palette[key]

func _box(parent: Node3D, pos: Vector3, size: Vector3, tint: Color, glow: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(parent,mesh,pos,tint,glow)

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, tint: Color, glow: bool = false) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _material(tint,glow)
	part.position = pos
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.visibility_range_end = 35.0
	parent.add_child(part)
	return part
