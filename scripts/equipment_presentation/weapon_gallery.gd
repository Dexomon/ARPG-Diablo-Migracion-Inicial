extends Control
## Independent visual inspection of the actual assets. Not an inventory.
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const Geometry=preload("res://scripts/equipment_presentation/geometry.gd")
var _catalog=Catalog.new()
var _stage:Node3D
var _actor:Node3D
var _camera:Camera3D
var _viewport:SubViewport
var _label:Label
var _preview:TextureRect
var _selected:Dictionary={}
var _buttons:Dictionary={}
var _active_id:=""
var _show_mesh:=true
var _host:SubViewportContainer

func _ready() -> void:
	var bg:=ColorRect.new()
	bg.color=Color("#111922")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var margins:=MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margins.add_theme_constant_override("margin_"+side,16)
	var stack:=VBoxContainer.new()
	margins.add_child(stack)
	var title:=Label.new()
	title.text="EDRAN · GALERÍA DE FORJA | QA SIN PARTIDA"
	title.add_theme_font_size_override("font_size",22)
	stack.add_child(title)
	var body:=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(body)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size.x=240
	scroll.follow_focus=true
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list:=VBoxContainer.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for row in Catalog.all():
		var b:=Button.new()
		b.text=row.name
		b.custom_minimum_size.y=36
		b.toggle_mode=true
		b.pressed.connect(func(): select_base(row.baseId))
		list.add_child(b)
		_buttons[row.baseId]=b
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var views:=HBoxContainer.new()
	views.size_flags_vertical=Control.SIZE_EXPAND_FILL
	right.add_child(views)
	_host=SubViewportContainer.new()
	_host.stretch=true
	_host.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	views.add_child(_host)
	_viewport=SubViewport.new()
	_viewport.own_world_3d=true
	_host.add_child(_viewport)
	_stage=Node3D.new()
	_viewport.add_child(_stage)
	var world:=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.background_color=Color("#151e29")
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("#c8dcf7")
	world.environment.ambient_light_energy=.8
	_stage.add_child(world)
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-30,-35,0)
	key.light_color=Color("#ffe0aa")
	key.light_energy=1.6
	_stage.add_child(key)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.position=Vector3(0,0,4)
	_camera.current=true
	_stage.add_child(_camera)
	_viewport.size_changed.connect(_frame)
	_preview=TextureRect.new()
	_preview.custom_minimum_size=Vector2(190,190)
	_preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	views.add_child(_preview)
	var controls:=HBoxContainer.new()
	right.add_child(controls)
	for pair in [["Girar −45°",-45.0],["Girar +45°",45.0]]:
		var b:=Button.new()
		b.text=pair[0]
		b.custom_minimum_size.y=40
		b.pressed.connect(func(): rotate_model(pair[1]))
		controls.add_child(b)
	var toggle:=Button.new()
	toggle.text="Alternar vista 3D / lámina"
	toggle.custom_minimum_size.y=40
	toggle.pressed.connect(func():
		_show_mesh=not _show_mesh
		_host.visible=_show_mesh
		if _show_mesh: select_base(_active_id)
		else: _release())
	controls.add_child(toggle)
	_label=Label.new()
	_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_label)
	_label.custom_minimum_size.y=44
	select_base(Catalog.WEAPON_IDS[0])
	_buttons[_active_id].grab_focus()

func _release() -> void:
	if is_instance_valid(_actor):
		_stage.remove_child(_actor)
		_actor.queue_free()
	_actor=null

func select_base(id:String) -> bool:
	var row:=Catalog.describe(id,"arma")
	if row.is_empty(): return false
	_release()
	_active_id=id
	_selected=row
	for key in _buttons: _buttons[key].set_pressed_no_signal(key==id)
	_preview.texture=load(row.previewPath) as Texture2D if ResourceLoader.exists(row.previewPath) else null
	if _show_mesh:
		_actor=_catalog.instantiate_model(id,"arma")
		if _actor!=null:
			_stage.add_child(_actor)
			_actor.rotation_degrees.y=16
			_frame()
	var summary:Dictionary=Geometry.meshes(_actor,_actor) if _actor!=null else {}
	_label.text="%s · %s · %s"%[row.name,", ".join(row.classes),"%d triángulos / %d materiales"%[summary.triangles,summary.materials.size()] if not summary.is_empty() else "Modelo no disponible o vista lámina"]
	return true

func _frame() -> void:
	if _actor==null or _camera==null: return
	var a:AABB=Geometry.meshes(_actor,_actor).bounds
	var center:Vector3=_actor.transform*a.get_center()
	_camera.position=center+Vector3(0,0,4)
	var aspect:=maxf(.15,float(_viewport.size.x)/maxf(1.0,_viewport.size.y))
	_camera.size=maxf(a.size.y,maxf(a.size.x,a.size.z)/minf(aspect,1.0))*1.34

func rotate_model(degrees:float) -> bool:
	if not is_finite(degrees) or not is_instance_valid(_actor): return false
	_actor.rotation_degrees.y=fposmod(_actor.rotation_degrees.y+degrees,360)
	_frame()
	return true

func inspection() -> Dictionary:
	return {"baseId":_active_id,"mesh":is_instance_valid(_actor),"cache":_catalog.inspection(),"text":_label.text,"nodes":_stage.get_child_count(),"preview":_preview.texture!=null}
