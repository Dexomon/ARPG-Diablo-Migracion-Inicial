extends RefCounted
const DATA="res://assets/edran_v2_goblin_realm_art/kits.json"
static func kit(id:String)->Dictionary:
	var a=JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not a is Array:return {}
	for k in a:
		if k.id==id:return k.duplicate(true)
	return {}
## Decoration only. B 072B supplies confirmed realm reference, not a new world.
static func build(reference:Dictionary,placements:Array,query:Callable)->Node3D:
	if reference.get("confirmed")!=true or reference.get("visible")!=true or reference.get("discoveryConfirmed")!=true or not query.is_valid():return null
	var k:=kit(str(reference.get("id","")))
	if k.is_empty() or placements.size()>24:return null
	var root:=Node3D.new()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(k.palette)
	mat.roughness=.9
	var gold:=StandardMaterial3D.new()
	gold.albedo_color=Color("#cdb377")
	var used:Dictionary={}
	for p in placements:
		if not p is Dictionary or not p.get("cell") is Vector2i or not p.get("position") is Vector3 or not p.position.is_finite() or p.get("kind") not in k.art:root.free();return null
		if p.get("decorativeApproved")!=true or used.has(p.cell):continue
		var q=query.call(Rect2i(p.cell,Vector2i.ONE))
		if not q is Dictionary or q.get("ok")!=true or q.get("walkable")!=false:continue
		used[p.cell]=true
		var holder:=Node3D.new()
		holder.position=p.position
		root.add_child(holder)
		match p.kind:
			"arch":
				var post:=BoxMesh.new();post.size=Vector3(.18,1.2,.18)
				for x in [-.32,.32]:_part(holder,post,mat,Vector3(x,.6,0))
				var top:=BoxMesh.new();top.size=Vector3(.82,.18,.2)
				_part(holder,top,gold,Vector3(0,1.28,0))
			"chest_shell":
				var box:=BoxMesh.new();box.size=Vector3(.65,.32,.38)
				_part(holder,box,mat,Vector3(0,.16,0))
				var lid:=BoxMesh.new();lid.size=Vector3(.68,.1,.4)
				_part(holder,lid,gold,Vector3(0,.37,0))
			"faerie_mushroom":
				var stem:=CylinderMesh.new();stem.top_radius=.09;stem.bottom_radius=.12;stem.height=.36
				_part(holder,stem,mat,Vector3(0,.18,0))
				var cap:=SphereMesh.new();cap.radius=.25;cap.height=.28
				_part(holder,cap,gold,Vector3(0,.4,0))
	return root
static func _part(root:Node3D,mesh:Mesh,mat:Material,pos:Vector3)->void:
	var n:=MeshInstance3D.new();n.mesh=mesh;n.material_override=mat;n.position=pos;root.add_child(n)
