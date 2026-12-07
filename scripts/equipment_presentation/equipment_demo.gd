extends Control
## Fixture-only preview, no authority, no inventory, no gameplay.
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const Classes=preload("res://scripts/class_presentation/catalog.gd")
const Preview=preload("res://scripts/equipment_presentation/equipment_preview.gd")
const Geometry=preload("res://scripts/equipment_presentation/geometry.gd")
const SLOT_LABELS=["Arma","Casco","Coraza","Guantes","Botas","Anillo","Amuleto"]
var _model:Dictionary={"revision":0,"classId":"guerrero","equipment":{},"reducedMotion":false}
var _preview:Node3D
var _class:OptionButton
var _slot:OptionButton
var _base:OptionButton
var _apply:Button
var _remove:Button
var _status:Label
var _piece:TextureRect
var _details:Label
var _view:SubViewport
var _camera:Camera3D
var _id_by_index:Array[String]=[]
var _portrait:TextureRect

func _label(parent:Node,caption:String,size_px:int=15) -> Label:
	var l:=Label.new()
	l.text=caption
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size_px)
	parent.add_child(l)
	return l
func _button(parent:Node,caption:String,action:Callable) -> Button:
	var b:=Button.new()
	b.text=caption
	b.custom_minimum_size.y=38
	b.pressed.connect(action)
	parent.add_child(b)
	return b
func _ready() -> void:
	var bg:=ColorRect.new()
	bg.color=Color("#121b24")
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins:=MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margins.add_theme_constant_override("margin_"+side,14)
	var root:=VBoxContainer.new()
	root.add_theme_constant_override("separation",7)
	margins.add_child(root)
	_label(root,"EDRAN · BANCO DE FORJA | QA · EQUIPO FICTICIO",23)
	_label(root,"Copia de personaje y pieza de referencia. No modifica inventario ni guardados.",14)
	var body:=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",12)
	root.add_child(body)
	var left:=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_child(left)
	var host:=SubViewportContainer.new()
	host.stretch=true
	host.custom_minimum_size.y=200
	host.size_flags_vertical=Control.SIZE_EXPAND_FILL
	left.add_child(host)
	_view=SubViewport.new()
	_view.own_world_3d=true
	host.add_child(_view)
	var stage:=Node3D.new()
	_view.add_child(stage)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#192431")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#cad7e3")
	env.environment.ambient_light_energy=.85
	stage.add_child(env)
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-40,-24,0)
	key.light_energy=1.5
	key.light_color=Color("#ffdeac")
	stage.add_child(key)
	var stone:=StandardMaterial3D.new()
	stone.albedo_color=Color("#39414b")
	for x in [0.0,1.65]:
		var disc:=MeshInstance3D.new()
		var mesh:=CylinderMesh.new()
		mesh.top_radius=.62
		mesh.bottom_radius=.68
		mesh.height=.12
		mesh.radial_segments=16
		disc.position=Vector3(x,-.06,0)
		disc.mesh=mesh
		disc.material_override=stone
		stage.add_child(disc)
	_preview=Preview.new()
	stage.add_child(_preview)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.position=Vector3(.70,1.20,7)
	_camera.current=true
	stage.add_child(_camera)
	_view.size_changed.connect(_frame)
	var controls:=HBoxContainer.new()
	left.add_child(controls)
	_button(controls,"↶ Personaje",func(): _preview.rotate_character(-45))
	_button(controls,"Personaje ↷",func(): _preview.rotate_character(45))
	var reduced:=CheckButton.new()
	reduced.text="Movimiento reducido"
	reduced.toggled.connect(func(on):
		_model.reducedMotion=on
		_model.revision+=1
		_update())
	controls.add_child(reduced)
	var right:=VBoxContainer.new()
	right.custom_minimum_size.x=318
	body.add_child(right)
	_label(right,"CLASE",14)
	_class=OptionButton.new()
	for row in Classes.all(): _class.add_item(row.name)
	_class.custom_minimum_size.y=36
	right.add_child(_class)
	_class.item_selected.connect(func(i): select_class(Classes.Classes.IDS[i]))
	_label(right,"RANURA Y BASE",14)
	_slot=OptionButton.new()
	for caption in SLOT_LABELS: _slot.add_item(caption)
	_slot.custom_minimum_size.y=36
	right.add_child(_slot)
	_slot.item_selected.connect(func(_i): _rebuild_choices())
	_base=OptionButton.new()
	_base.custom_minimum_size.y=36
	right.add_child(_base)
	var actions:=HBoxContainer.new()
	right.add_child(actions)
	_apply=_button(actions,"Previsualizar",_apply_item)
	_apply.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_remove=_button(actions,"Quitar vista",_remove_item)
	_remove.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_portrait=TextureRect.new()
	_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.custom_minimum_size=Vector2(80,80)
	right.add_child(_portrait)
	_portrait.hide()
	var detail_row:=HBoxContainer.new()
	detail_row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	right.add_child(detail_row)
	_piece=TextureRect.new()
	_piece.custom_minimum_size=Vector2(104,104)
	_piece.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_piece.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail_row.add_child(_piece)
	_details=_label(detail_row,"",14)
	_details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_status=_label(root,"",14)
	_status.custom_minimum_size.y=40
	_rebuild_choices()
	_apply_item()

func _frame() -> void:
	if _camera==null: return
	var ratio:=maxf(.15,float(_view.size.x)/maxf(1.0,_view.size.y))
	_camera.size=maxf(3.05,4.15/ratio)

func select_class(id:String) -> bool:
	if not Classes.Classes.valid(id): return false
	_model.classId=id
	_model.equipment={}
	_model.revision+=1
	_class.select(Classes.Classes.IDS.find(id))
	_update()
	_rebuild_choices()
	return true

func _rebuild_choices() -> void:
	_base.clear()
	_id_by_index.clear()
	var slot:String=Preview.SLOTS[_slot.selected]
	var rows:Array=Catalog.all() if slot=="arma" else [Catalog.describe(slot,slot)]
	for row in rows:
		if row.is_empty() or _model.classId not in row.classes: continue
		_base.add_item(row.name)
		_id_by_index.append(row.baseId)
	_apply.disabled=_id_by_index.is_empty()
	_update()

func select_slot(slot:String) -> bool:
	var i:int=Preview.SLOTS.find(slot)
	if i<0: return false
	_slot.select(i)
	_rebuild_choices()
	return true

func _apply_item() -> void:
	var i:=_base.selected
	if i<0 or i>=_id_by_index.size(): return
	_model.equipment[Preview.SLOTS[_slot.selected]]=_id_by_index[i]
	_model.revision+=1
	_update()

func _remove_item() -> void:
	_model.equipment.erase(Preview.SLOTS[_slot.selected])
	_model.revision+=1
	_update()

func _update() -> void:
	if not is_instance_valid(_preview) or not is_instance_valid(_details): return
	if not _preview.configure(_model):
		_status.text="Entrada inválida (sin cambios)."
		return
	var slot:String=Preview.SLOTS[_slot.selected]
	_preview.show_reference(slot)
	var state:Dictionary=_preview.inspection()
	_portrait.visible=not state.characterAvailable
	if _portrait.visible: _portrait.texture=Classes.visual(_model.classId,"portrait").texture
	var detail:Dictionary=state.states.get(slot,{})
	_remove.disabled=detail.is_empty()
	_piece.texture=null
	if not detail.is_empty():
		var row:=Catalog.describe(detail.baseId,slot)
		if not row.previewPath.is_empty() and ResourceLoader.exists(row.previewPath): _piece.texture=load(row.previewPath) as Texture2D
	var message:String={
		"mounted_rigid_preview":"Montaje rígido en pivote existente (copia QA).",
		"reference":"Referencia separada; no se viste sobre la malla base.",
		"unavailable":"Sin representación 3D disponible."
	}.get(detail.get("mode",""),"Sin pieza solicitada.")
	_details.text=detail.get("name","Sin pieza")+"\n"+message
	var reason: String = {
		"rig_requires_skinned_fit":"Falta rig y ajuste por clase.",
		"missing_character":"Modelo de clase ausente.",
		"missing_verified_anchor":"No hay pivote compatible.",
		"grip_not_verified":"Agarre no validado para esta clase.",
		"missing_model":"GLB ausente; se conserva ficha.",
		"not_modeled":"Accesorio sin malla a esta escala.",
		"mount_failed":"Montaje no disponible."
	}.get(detail.get("reason",""),"")
	_status.text="QA · %s · Armadura base permanece. %s"%[Classes.describe(_model.classId).name,reason]
	if not state.characterAvailable: _status.text+=" Personaje no disponible; sólo pieza separada."
	_frame()

func inspection() -> Dictionary:
	return {"preview":_preview.inspection(),"applyRect":_apply.get_global_rect(),"removeRect":_remove.get_global_rect(),"classRect":_class.get_global_rect(),"slotRect":_slot.get_global_rect(),"message":_details.text}
