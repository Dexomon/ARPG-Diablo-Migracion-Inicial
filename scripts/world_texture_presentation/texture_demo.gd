extends Control
## QA gallery: original geometry, no level or actor dependencies.
const Kit=preload("res://scripts/world_texture_presentation/world_materials.gd")
var _kit:=Kit.new()
var _biome:OptionButton
var _detail:CheckButton
var _swatches:VBoxContainer
var _samples:Dictionary={}
var _status:Label
var _camera:Camera3D
var _view:SubViewport
func _ready()->void:
	var bg:=ColorRect.new()
	bg.color=Color("#151c23")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var root:=VBoxContainer.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation",8)
	var title:=Label.new()
	title.text="EDRAN · TALLER DE SUPERFICIES | QA"
	title.add_theme_font_size_override("font_size",23)
	root.add_child(title)
	var bar:=HBoxContainer.new()
	root.add_child(bar)
	_biome=OptionButton.new()
	for id in Kit.BIOMES: _biome.add_item(id)
	bar.add_child(_biome)
	_biome.custom_minimum_size=Vector2(180,40)
	_biome.item_selected.connect(func(_i):_apply())
	_detail=CheckButton.new()
	_detail.text="Texturas (vs. material plano)"
	_detail.button_pressed=true
	bar.add_child(_detail)
	_detail.toggled.connect(func(_v):_apply())
	var body:=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var host:=SubViewportContainer.new()
	host.stretch=true
	host.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	host.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(host)
	_view=SubViewport.new()
	_view.own_world_3d=true
	host.add_child(_view)
	var stage:=Node3D.new()
	_view.add_child(stage)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#202b34")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#d8e3e8")
	env.environment.ambient_light_energy=.75
	stage.add_child(env)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-40,-35,0)
	light.light_energy=1.2
	stage.add_child(light)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.position=Vector3(7,6,9)
	stage.add_child(_camera)
	_camera.look_at(Vector3(0,.9,0))
	_camera.current=true
	_view.size_changed.connect(_frame)
	# Own original mesh forms. Unit-UV on Plane/Quad, circumference and height on cylinder.
	_sample(stage,"ground",PlaneMesh.new(),Vector3(0,0,0),Vector2(7,6))
	var floor_mesh:PlaneMesh=_samples.ground.node.mesh
	floor_mesh.size=Vector2(7,6)
	var trunk:=CylinderMesh.new()
	trunk.top_radius=.23
	trunk.bottom_radius=.36
	trunk.height=2.0
	_sample(stage,"bark",trunk,Vector3(-2,1,-.4),Vector2(1.8,2))
	var canopy:=SphereMesh.new()
	canopy.radius=.95
	canopy.height=1.8
	_sample(stage,"leaves",canopy,Vector3(-2,2.35,-.4),Vector2(5.9,2.8))
	var wall:=QuadMesh.new()
	wall.size=Vector2(2.7,1.8)
	_sample(stage,"plaster",wall,Vector3(.9,.95,-.7),wall.size)
	var side:=QuadMesh.new()
	side.size=Vector2(1.3,1.8)
	_sample(stage,"stone",side,Vector3(2.25,.95,-1.35),side.size)
	_samples.stone.node.rotation_degrees.y=90
	var door:=QuadMesh.new()
	door.size=Vector2(.85,1.35)
	_sample(stage,"wood",door,Vector3(.8,.7,-.68),door.size)
	var roof:=QuadMesh.new()
	roof.size=Vector2(3.1,1.6)
	_sample(stage,"roof",roof,Vector3(.9,2.12,-.65),roof.size)
	_samples.roof.node.rotation_degrees.x=-55
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size.x=226
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_swatches=VBoxContainer.new()
	_swatches.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(_swatches)
	_status=Label.new()
	_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_status)
	_apply()
func _sample(stage:Node3D,id:String,mesh:Mesh,at:Vector3,span:Vector2)->void:
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.position=at
	stage.add_child(node)
	_samples[id]={"node":node,"span":span}
func _frame()->void:
	if _camera!=null: _camera.size=maxf(7.7,8.0/maxf(.2,float(_view.size.x)/maxf(1.,_view.size.y)))
func select_biome(id:String)->bool:
	var i:=Kit.BIOMES.find(id)
	if i<0: return false
	_biome.select(i)
	_apply()
	return true
func set_detail(on:bool)->void:
	_detail.set_pressed_no_signal(on)
	_apply()
func _apply()->void:
	for child in _swatches.get_children(): child.free()
	var id:String=Kit.BIOMES[_biome.selected]
	var text_count:=0
	for surface in Kit.SURFACES:
		var sample:Dictionary=_samples[surface]
		var result:=_kit.material_for_span(surface,id,sample.span,_detail.button_pressed)
		sample.node.material_override=result.material
		sample.result=result
		if result.textured: text_count+=1
		var row:=HBoxContainer.new()
		_swatches.add_child(row)
		if result.textured:
			var im:=TextureRect.new()
			im.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			im.custom_minimum_size=Vector2(56,56)
			im.texture=result.material.albedo_texture
			row.add_child(im)
		else:
			var color:=ColorRect.new()
			color.color=Color(result.fallback)
			color.custom_minimum_size=Vector2(56,56)
			row.add_child(color)
		var desc:=Label.new()
		desc.text="%s\n%.1f m/tile"%[surface,result.tileMeters]
		desc.tooltip_text=result.reason
		row.add_child(desc)
	_frame()
	_status.text="%s · %d / 7 texturas · Mallas y materiales de prueba; sin tocar mapas."%[id,text_count]
func inspection()->Dictionary:
	var nodes:Dictionary={}
	for surface in _samples: nodes[surface]=_samples[surface].result
	return {"samples":nodes,"cache":_kit.inspection(),"biomeRect":_biome.get_global_rect(),"detailRect":_detail.get_global_rect()}
