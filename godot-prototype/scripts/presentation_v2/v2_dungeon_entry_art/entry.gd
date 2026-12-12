extends RefCounted
const DATA:="res://assets/edran_v2_dungeon_entry_art/variants.json"
static func spec(id:String)->Dictionary:
	var raw=JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not raw is Array:return {}
	for r in raw:
		if r.id==id:return r.duplicate(true)
	return {}
## Decorative side monument only, never positioned on an approach unless explicitly approved.
static func build(reference:Dictionary,placement:Dictionary)->Node3D:
	if reference.get("confirmed")!=true or reference.get("visible")!=true or reference.get("available")!=true or placement.get("decorativeApproved")!=true:return null
	var v:=spec(str(reference.get("id","")))
	if v.is_empty() or reference.get("kind")!=v.kind:return null
	var turn=placement.get("quarterTurn")
	var pos=placement.get("position")
	var space=placement.get("footprint")
	if not turn is int or turn not in [0,1,2,3] or not pos is Vector3 or not pos.is_finite() or not space is Vector2 or not space.is_finite():return null
	var ext:=Vector2(float(v.width),float(v.depth))
	if turn%2==1:ext=Vector2(ext.y,ext.x)
	if space.x<ext.x or space.y<ext.y:return null
	var root:=Node3D.new()
	root.position=pos
	root.rotation.y=float(turn)*PI*.5
	var stone:=StandardMaterial3D.new()
	stone.albedo_color=Color(v.base)
	stone.roughness=.95
	var trim:=StandardMaterial3D.new()
	trim.albedo_color=Color(v.accent)
	trim.roughness=.8
	var h:=float(v.height)
	var w:=float(v.width)
	var d:=float(v.depth)
	var base:=BoxMesh.new();base.size=Vector3(w,.18,d)
	_add(root,base,stone,Vector3(0,.09,0))
	var pillar:PrimitiveMesh
	if v.kind=="regional_cave":
		var p:=CylinderMesh.new();p.top_radius=.25;p.bottom_radius=.46;p.height=h;p.radial_segments=5;pillar=p
	else:
		var p:=BoxMesh.new();p.size=Vector3(.55,h,.6);pillar=p
	for sign_value in [-1.0,1.0]:_add(root,pillar,stone,Vector3(sign_value*(w*.5-.5),h*.5+.18,0))
	var cap:=BoxMesh.new();cap.size=Vector3(w,.3,.68)
	_add(root,cap,trim,Vector3(0,h+.25,0))
	if v.kind=="sealed_crypt":
		var seal:=CylinderMesh.new();seal.top_radius=.38;seal.bottom_radius=.38;seal.height=.2;seal.radial_segments=6
		_add(root,seal,trim,Vector3(0,h*.75,0.4))
	var label:=Label3D.new()
	label.text=str(v.title)+" · Acto "+str(int(v.act)+1)+("\nRetorno confirmado" if reference.get("returnConfirmed")==true else "\nRetorno no confirmado")
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=32
	label.pixel_size=.008
	label.outline_size=8
	label.position=Vector3(0,h+.7,0)
	root.add_child(label)
	return root
static func _add(root:Node3D,mesh:Mesh,mat:Material,pos:Vector3)->void:
	var n:=MeshInstance3D.new();n.mesh=mesh;n.material_override=mat;n.position=pos;root.add_child(n)
