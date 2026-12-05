extends Node3D
const Gen := preload("res://scripts/region_core/region_generator.gd")
const View := preload("res://scripts/slice_landmark_view/view.gd")
const Kit := preload("res://scripts/interior_kit/view.gd")
const Rooms := preload("res://scripts/interior_kit/catalog.gd")
const DIRS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var camera: Camera3D
var focus: Array[Vector3]=[]
var index:=0
func _ready()->void:
	var room:=Kit.new()
	add_child(room)
	room.build(Rooms.make_room("town","refuge",6,6),6.0,Vector3(-18,0,-18))
	_floor_box(Vector3(0,-.2,0),Vector3(36,.4,36),Color("#62634d"))
	focus.append(Vector3.ZERO)
	for i in range(2):
		var id: String=["f0","r0"][i]
		var l:=Gen.generate(id,42,12,0)
		var t:=9.0 if id=="f0" else 6.0
		var center:=Vector3(450+450*i,0,0)
		var origin:=center-Vector3(l.width*.5,0,l.height*.5)*t
		var v:=View.new()
		add_child(v)
		assert(v.build(l,View.plan(l),{"origin":origin,"tileSize":t,"protectedCells":[]}))
		var path:=_path(l,View.plan(l))
		var all:Array[Vector3]=[]
		var colors:Array[Color]=[]
		for y in range(l.height):
			for x in range(l.width):
				if l.tiles[y][x]==0:
					all.append(origin+Vector3(x+.5,-.04/t,y+.5)*t)
					colors.append(Color("#91816c") if path.has(Vector2i(x,y)) else Color("#404e3c"))
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		var box:=BoxMesh.new()
		box.size=Vector3(t,.08,t)
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		box.material=mat
		mm.mesh=box
		mm.instance_count=all.size()
		for n in range(all.size()):
			mm.set_instance_transform(n,Transform3D(Basis.IDENTITY,all[n]))
			mm.set_instance_color(n,colors[n])
		var floor_batch:=MultiMeshInstance3D.new()
		floor_batch.multimesh=mm
		add_child(floor_batch)
		# Exact real gate positions only, no active gates.
		for g in l.gates:
			var p:=origin+Vector3(g.x+.5,0,g.y+.5)*t
			_floor_box(p+Vector3(0,.03,0),Vector3(t*.45,.06,t*.45),Color("#a9b6b3"))
		for row in v.inspection().pieces:
			if row.id.ends_with("/secret"): continue
			if not focus.has(origin+row.bounds.get_center()):
				if row.meshKey in ["root_ridge","roof","arch","route_notch","broken_pier"]:
					focus.append(origin+row.bounds.get_center())
		focus.append(center)
		print(id," ",v.inspection().selected," omitidos ",v.inspection().omitted)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=38
	camera.far=2000
	add_child(camera)
	camera.current=true
	_camera()
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-35,0)
	sun.light_energy=1.1
	add_child(sun)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#222d31")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#c7cbb8")
	env.environment.ambient_light_energy=.6
	add_child(env)
	var layer:=CanvasLayer.new()
	add_child(layer)
	var label:=Label.new()
	label.text="EDRAN · Recorrido candidato (demo sin gameplay)\nEspacio: siguiente vista | pardo: camino BFS | gris: puerta existente\nRefugio → Campos → Ruinas → retorno"
	label.position=Vector2(14,14)
	layer.add_child(label)
	if DisplayServer.get_name()=="headless":
		print("SLICE LANDMARK DEMO: ",focus.size()," vistas; sin render GPU")
		get_tree().quit()
func _camera()->void:
	var p:=focus[index]
	camera.position=p+Vector3(18,27,24)
	camera.look_at(p)
func _unhandled_input(e: InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_SPACE:
		index=(index+1)%focus.size()
		_camera()
func _floor_box(p:Vector3,s:Vector3,c:Color)->void:
	var n:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=s
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	b.material=m
	n.mesh=b
	n.position=p
	add_child(n)
func _path(l:Dictionary,plan:Dictionary)->Dictionary:
	var start:=Vector2i(l.entrance.x,l.entrance.y)
	var end:=start
	for g in l.gates:
		if g.toZone==("town" if l.zoneId=="f0" else "f0"): start=Vector2i(g.x,g.y)
		if l.zoneId=="f0" and g.toZone=="r0": end=Vector2i(g.x,g.y)
	if l.zoneId=="r0":
		for site in plan.sites.placements:
			if site.siteId=="site/r0/ruin": end=Vector2i(site.x,site.y)
	var blocked:Dictionary={}
	for lm in plan.landmarks.placements:
		for y in range(lm.y,lm.y+lm.height):
			for x in range(lm.x,lm.x+lm.width): blocked[Vector2i(x,y)]=true
	var q:Array[Vector2i]=[start]
	var prev:Dictionary={start:start}
	var head:=0
	while head<q.size():
		var p:=q[head]
		head+=1
		if p==end: break
		for d in DIRS:
			var n:Vector2i=p+d
			if n.x<0 or n.x>=l.width or n.y<0 or n.y>=l.height or l.tiles[n.y][n.x]!=0 or prev.has(n) or blocked.has(n): continue
			prev[n]=p
			q.append(n)
	var path:Dictionary={}
	while prev.has(end):
		path[end]=true
		if end==start: break
		end=prev[end]
	return path
