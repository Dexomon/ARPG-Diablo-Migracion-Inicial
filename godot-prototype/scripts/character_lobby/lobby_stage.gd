extends Node3D
## Original ceremonial stonework; presentation only. No gameplay world or actors.
signal picked(character_id: String)
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
const CAP := 7
const Doll = preload("res://scripts/character/hero_doll.gd")
const STEP := 1.76
const HEIGHT := 2.36
const PLINTH := 0.28
var _camera: Camera3D
var _slots: Array[Dictionary] = []
var _materials := {}
var _signature: Array = []
var _selected := ""
var _reduced := false
var _view_size := Vector2(640,360)
var _stone: Node3D
var _actors: Node3D
var _workshop:Node3D
var _camera_target := Vector3(0,1.35,9.8)
var _camera_size_target:=5.0
var _create := false
var _rotation := 0.0

func _ready() -> void:
	_stone=Node3D.new()
	add_child(_stone)
	_actors=Node3D.new()
	add_child(_actors)
	_materials={
		"floor":_material("#292d30"),"stone":_material("#353c43"),
		"dark":_material("#1b232a"),"bronze":_material("#967747",0.38),
		"fabric":_material("#314a4a"),"fire":_material("#f3b568",0.0,true),
		"selected":_material("#d7b575",0.30,true)
	}
	var heraldry:=_material("#ffffff")
	heraldry.albedo_texture=preload("res://assets/edran_character_lobby/oath_standard.svg")
	_materials["banner"]=heraldry
	_build_hall()
	_workshop=Node3D.new()
	add_child(_workshop)
	_build_workshop()
	_workshop.hide()
	var environment := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#141a22")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#b8c7d9")
	e.ambient_light_energy=0.72
	environment.environment=e
	add_child(environment)
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-48,-28,0)
	key.light_color=Color("#ffd7a5")
	key.light_energy=1.05
	key.shadow_enabled=false
	add_child(key)
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-25,145,0)
	fill.light_color=Color("#9bbfdd")
	fill.light_energy=0.65
	add_child(fill)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.current=true
	_camera.near=0.1
	_camera.far=55
	add_child(_camera)
	_camera.position=_camera_target
	_camera.look_at(Vector3(0,1.35,0))
	set_process(false)
	resize_view(_view_size)

func _material(hex: String, metallic: float=0.0, glow: bool=false) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(hex)
	m.roughness=0.84
	m.metallic=metallic
	if glow:
		m.emission_enabled=true
		m.emission=Color(hex)
		m.emission_energy_multiplier=0.4
	return m

func _mesh(parent:Node3D, mesh:Mesh, pos:Vector3, material:Material) -> MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=material
	n.position=pos
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

func _box(parent:Node3D, pos:Vector3, size:Vector3, mat:String) -> MeshInstance3D:
	var b:=BoxMesh.new()
	b.size=size
	return _mesh(parent,b,pos,_materials[mat])

func _disc(parent:Node3D, pos:Vector3, radius:float, height:float, mat:String, segments:int=12) -> MeshInstance3D:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=height
	mesh.radial_segments=segments
	mesh.rings=1
	return _mesh(parent,mesh,pos,_materials[mat])

func _build_hall() -> void:
	_box(_stone,Vector3(0,-0.15,-1),Vector3(19,0.3,13),"floor")
	_box(_stone,Vector3(0,2,-3.9),Vector3(19,4,0.5),"dark")
	_box(_stone,Vector3(0,0.16,-3.5),Vector3(18,0.3,1.5),"stone")
	# Framed alcoves and bronze beams; asymmetric diamond banners of the Refugio.
	for x in [-7.2,-4.8,-2.4,0.0,2.4,4.8,7.2]:
		_box(_stone,Vector3(x,1.85,-3.3),Vector3(0.36,3.7,0.55),"stone")
		_box(_stone,Vector3(x,0.18,-3.3),Vector3(0.64,0.36,0.83),"dark")
		_box(_stone,Vector3(x,3.42,-3.3),Vector3(0.72,0.24,0.84),"bronze")
	_box(_stone,Vector3(0,3.78,-3.3),Vector3(16.5,0.28,0.6),"stone")
	for x in [-6.0,-3.6,3.6,6.0]:
		_box(_stone,Vector3(x,2.55,-3.56),Vector3(1.48,1.9,0.11),"fabric")
		_box(_stone,Vector3(x,3.55,-3.42),Vector3(1.7,0.12,0.19),"bronze")
		var textile:=QuadMesh.new()
		textile.size=Vector2(1.44,1.86)
		_mesh(_stone,textile,Vector3(x,2.55,-3.492),_materials.banner)
	for x in [-7.7,-2.9,2.9,7.7]:
		_disc(_stone,Vector3(x,0.56,-1.95),0.3,1.12,"stone")
		_disc(_stone,Vector3(x,1.16,-1.95),0.44,0.17,"bronze")
		_disc(_stone,Vector3(x,1.28,-1.95),0.26,0.12,"fire",8)
	for z in [-2.4,-0.9,0.9,2.5]:
		_box(_stone,Vector3(0,0.012,z),Vector3(15.7,0.024,0.045),"bronze")
	for x in [-8.0,8.0]:
		_box(_stone,Vector3(x,0.025,0),Vector3(0.055,0.04,7),"bronze")

func _build_workshop() -> void:
	# An original lit oath alcove, revealed only during creation.
	for x in [-1.63,1.63]:
		_box(_workshop,Vector3(x,1.76,-2.1),Vector3(0.20,3.52,0.24),"stone")
		_disc(_workshop,Vector3(x,0.40,-0.84),0.30,0.8,"stone")
		_disc(_workshop,Vector3(x,0.85,-0.84),0.36,0.15,"bronze")
		_disc(_workshop,Vector3(x,0.97,-0.84),0.18,0.12,"fire",8)
	var inlay:=_material("#ffffff")
	inlay.albedo_texture=preload("res://assets/edran_character_lobby/workshop_seal.svg")
	inlay.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var seal:=QuadMesh.new()
	seal.size=Vector2(2.65,2.65)
	var floor_seal:=_mesh(_workshop,seal,Vector3(0,0.026,0),inlay)
	floor_seal.rotation_degrees.x=-90
	var torus:=TorusMesh.new()
	torus.inner_radius=0.91
	torus.outer_radius=0.97
	torus.rings=24
	torus.ring_segments=8
	_mesh(_workshop,torus,Vector3(0,0.03,0),_materials.bronze)

func resize_view(dims:Vector2) -> void:
	_view_size=Vector2(maxf(1,dims.x),maxf(1,dims.y))
	if _camera==null: return
	# Resize snaps framing; selection alone uses a restrained ease.
	_update_target()
	_snap()

func set_roster(rows:Array, selected:String, reduced_motion:bool, creation:bool=false) -> void:
	_reduced=reduced_motion
	var signature:Array=[]
	var visible_rows := {}
	for row in rows.slice(0,CAP):
		visible_rows[row.id] = row
		# Only load the D catalog's own canonical paths, never profile paths.
		var look: Dictionary = row.get("appearance",{})
		signature.append([row.id,row.classId,row.status,look.is_empty(),Doll.Look.lineage(look)])
	if signature!=_signature or creation!=_create or _slots.is_empty():
		_clear_actors()
		_signature=signature.duplicate(true)
		_create=creation
		_workshop.visible=creation
		_rotation=0.0
		var total:=1 if creation else CAP
		var count:=mini(rows.size(),total)
		var start:=int(floor((total-count)/2.0))
		for i in total:
			var row:Dictionary=rows[i-start] if i>=start and i<start+count else {}
			_make_slot(i,total,row)
		# Recompute projection only when layout type changes.
		resize_view(_view_size)
	for slot in _slots:
		if not slot.has("doll"): continue
		var row: Dictionary = visible_rows[slot.id]
		slot.doll.update_look(Doll.Look.normalized(row.classId,row.appearance),row.get("worn",[]))
	_selected=selected
	_update_selection()
	_update_target()
	if _reduced: _snap()
	set_process(not _reduced)

func preview_gesture(clip: String) -> bool:
	if not _create or _reduced or _slots.size()!=1 or not _slots[0].has("doll"):
		return false
	var doll: Doll = _slots[0].doll
	if Doll.Look.lineage(doll._look)=="human" and Doll.Look.sex(doll._look)=="m" and Doll.Look.attire(doll._look)=="classic": return false
	var player := doll.animator
	var name_in_bank := "defeat" if clip=="defeat" else "edran_c/"+clip
	if not player.has_animation(name_in_bank): return false
	player.clear_queue()
	player.stop(true)
	player.play(name_in_bank,.1)
	if player.get_animation(name_in_bank).loop_mode==Animation.LOOP_NONE:
		player.queue("edran_c/idle")
	return true

func _make_slot(i:int,total:int,row:Dictionary) -> void:
	var pivot:=Node3D.new()
	pivot.position=Vector3((i-(total-1)*0.5)*STEP,0,0)
	_actors.add_child(pivot)
	_disc(pivot,Vector3(0,0.09,0),0.77,0.18,"stone")
	var rim:=_disc(pivot,Vector3(0,0.19,0),0.75,0.055,"bronze")
	_disc(pivot,Vector3(0,0.23,0),0.67,0.08,"dark")
	var slot:Dictionary={"id":row.get("id",""),"classId":row.get("classId",""),"pivot":pivot,"rim":rim,"model":null,"player":null,"clip":"","fallback":false,"height":0.0}
	if not row.is_empty():
		var container:=Node3D.new()
		container.position.y=PLINTH
		pivot.add_child(container)
		slot.model=container
		var look := Doll.Look.normalized(row.classId,row.get("appearance",{}))
		if look.is_empty():
			_load_actor(slot,container,row.classId)
		else:
			var doll := Doll.new()
			container.add_child(doll)
			doll.build(look,row.get("worn",[]))
			slot.doll = doll
			slot.player = doll.animator
			slot.clip = "edran_c/idle"
			var bounds := _bounds(doll,container)
			var zoom := HEIGHT/1.96
			if Doll.Look.lineage(look)!="human" and bounds.has_volume():
				zoom = minf(HEIGHT/bounds.size.y,1.48/bounds.size.x)
			container.scale = Vector3.ONE*zoom
			slot.height = bounds.size.y*zoom
			slot.player.play(slot.clip)
			slot.player.advance(0.0)
			if _reduced: slot.player.pause()
	_slots.append(slot)

func _find_player(node:Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for ch in node.get_children():
		var found:=_find_player(ch)
		if found!=null: return found
	return null

func _bounds(node:Node, origin:Node3D) -> AABB:
	var result:=AABB()
	var got:=false
	if node is MeshInstance3D and node.mesh!=null:
		# Transform each local vertex of the mesh's AABB into the common model root.
		var transform:Transform3D=origin.global_transform.affine_inverse()*node.global_transform
		var aabb:AABB=node.get_aabb()
		for corner in 8:
			var p:Vector3=transform*aabb.get_endpoint(corner)
			if not got:
				result=AABB(p,Vector3.ZERO)
				got=true
			else: result=result.expand(p)
	for child in node.get_children():
		var next:=_bounds(child,origin)
		if next.has_volume():
			result=result.merge(next) if got else next
			got=true
	return result

func _load_actor(slot:Dictionary,container:Node3D,class_id:String) -> void:
	var info:=Catalog.describe(class_id)
	var path:String=info.get("referenceModelPath","")
	var scene:PackedScene=null
	if not path.is_empty() and ResourceLoader.exists(path): scene=load(path) as PackedScene
	if scene!=null:
		var node:=scene.instantiate()
		if node is Node3D:
			container.add_child(node)
			node.rotation_degrees.y=-90 # Original models face +X; camera looks from +Z.
			var bounds:=_bounds(node,container)
			var anim:=_find_player(node)
			var clip:=""
			if anim!=null:
				for name in anim.get_animation_list():
					if String(name)=="idle" or String(name).ends_with("/idle") or String(name).ends_with("_idle"):
						clip=String(name)
						break
			if bounds.size.y>0.01 and bounds.size.is_finite() and not clip.is_empty():
				# Both tall and wide classes fit their own plinth.
				var scale_factor:=minf(HEIGHT/bounds.size.y,1.48/maxf(0.01,bounds.size.x))
				node.scale*=scale_factor
				node.position=Vector3(-bounds.get_center().x,-bounds.position.y,-bounds.get_center().z)*scale_factor
				slot.height=bounds.size.y*scale_factor
				slot.player=anim
				slot.clip=clip
				# Imported Animation resources shared with gameplay: never mutate loop_mode.
				anim.play(clip)
				if _reduced: anim.pause()
				anim.animation_finished.connect(func(ended): _replay_idle(anim,clip,ended))
				return
			node.free()
		else: node.free()
	slot.fallback=true
	var art:=Sprite3D.new()
	art.texture=Catalog.visual(class_id,"portrait").texture
	art.pixel_size=1.36/256.0
	art.position.y=1.04
	art.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	container.add_child(art)
	slot.height=1.72

func _replay_idle(anim:AnimationPlayer,clip:String,ended:StringName) -> void:
	if not _reduced and String(ended)==clip and is_instance_valid(anim): anim.play(clip)

func _update_selection() -> void:
	for slot in _slots:
		var selected:bool=not slot.id.is_empty() and slot.id==_selected
		slot.rim.material_override=_materials.selected if selected else _materials.bronze
		if is_instance_valid(slot.player):
			if _reduced: slot.player.pause()
			elif not slot.player.is_playing():
				slot.player.play(slot.clip)

func _update_target() -> void:
	if _camera==null: return
	var x:=0.0
	for slot in _slots:
		if slot.id==_selected and not _selected.is_empty(): x=clampf(slot.pivot.position.x*0.08,-0.46,0.46)
	_camera_target=Vector3(x,2.52,9.8)
	var aspect:=_view_size.x/_view_size.y
	var occupied:=_slots.filter(func(slot): return not slot.id.is_empty()).size()
	var width:=14.2
	if not _selected.is_empty() and occupied>0:
		width=13.5 if occupied>=6 else maxf(8.3,float(occupied)*STEP+3.0)
	if _create: width=2.32 if not _slots.is_empty() and _slots[0].has("doll") else 4.0
	_camera_size_target=maxf(3.6,width/aspect)

func _snap() -> void:
	if _camera!=null:
		_camera.position=_camera_target
		_camera.size=_camera_size_target
		_camera.look_at(Vector3(_camera_target.x,1.44,0))

func _process(delta:float) -> void:
	if _camera==null: return
	_camera.position=_camera.position.lerp(_camera_target,1.0-exp(-delta*6.0))
	_camera.size=lerpf(_camera.size,_camera_size_target,1.0-exp(-delta*6.0))
	_camera.look_at(Vector3(_camera.position.x,1.44,0))

func rotate_preview(degrees:float) -> bool:
	if not is_finite(degrees) or not _create or _slots.size()!=1 or not is_instance_valid(_slots[0].model) or _slots[0].fallback: return false
	_rotation=fposmod(_rotation+degrees,360)
	_slots[0].model.rotation_degrees.y=_rotation
	return true

func pick_at(point:Vector2) -> String:
	if _camera==null: return ""
	var closest:=""
	var distance:=INF
	for slot in _slots:
		if slot.id.is_empty(): continue
		var rect:=_body_rect(slot)
		var plinth:=_project_bounds(slot.pivot,AABB(Vector3(-0.77,0,-0.77),Vector3(1.54,PLINTH,1.54)))
		if rect.grow(3.0).has_point(point) or plinth.has_point(point):
			var d:=point.distance_squared_to(rect.get_center())
			if d<distance:
				distance=d
				closest=slot.id
	return closest

func _body_rect(slot:Dictionary) -> Rect2:
	var pivot:Node3D=slot.pivot
	var bounds:=AABB(Vector3(-0.77,PLINTH, -0.1),Vector3(1.54,maxf(slot.height,0.1),0.2))
	if is_instance_valid(slot.model) and not slot.fallback:
		var measured:=_bounds(slot.model,pivot)
		if measured.has_volume(): bounds=measured
	return _project_bounds(pivot,bounds)

func _project_bounds(pivot:Node3D,bounds:AABB) -> Rect2:
	var rect:=Rect2(_camera.unproject_position(pivot.global_transform*bounds.get_endpoint(0)),Vector2.ZERO)
	for i in range(1,8):
		rect=rect.expand(_camera.unproject_position(pivot.global_transform*bounds.get_endpoint(i)))
	return rect

func _clear_actors() -> void:
	_slots.clear()
	for child in _actors.get_children(): child.free()

func inspection() -> Dictionary:
	var entries:Array=[]
	for slot in _slots:
		var body_rect:=_body_rect(slot)
		var point:=body_rect.get_center()
		entries.append({"id":slot.id,"classId":slot.classId,"idle":slot.clip,"playing":is_instance_valid(slot.player) and slot.player.is_playing(),"fallback":slot.fallback,"height":slot.height,"center":point,"bodyRect":body_rect,"plinthPoint":_camera.unproject_position(slot.pivot.position+Vector3(0,0.13,0)),"position":slot.pivot.position})
	return {"slots":entries,"models":entries.filter(func(row):return not row.id.is_empty() and not row.fallback).size(),"selected":_selected,"reducedMotion":_reduced,"cameraSize":_camera.size,"viewportSize":_view_size,"rotation":_rotation}
