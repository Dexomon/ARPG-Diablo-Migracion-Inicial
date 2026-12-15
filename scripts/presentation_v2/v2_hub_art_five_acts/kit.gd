extends RefCounted
const MANIFEST := "res://assets/edran_v2_hub_art_five_acts/manifest.json"
static func kit(id: String) -> Dictionary:
	var raw = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not raw is Dictionary: return {}
	for row in raw.get("kits", []):
		if row.id == id: return row.duplicate(true)
	return {}

## Caller supplies a previously reserved, decorative cell. Never reserves space or travels.
static func build(id: String, placement: Dictionary) -> Node3D:
	var spec := kit(id)
	if spec.is_empty() or placement.get("decorativeApproved") != true: return null
	var position = placement.get("position")
	var available = placement.get("footprint")
	if not position is Vector3 or not position.is_finite() or not available is Vector2 or not available.is_finite() or available.x < 3.6 or available.y < 3.6: return null
	var root := Node3D.new()
	root.position = position
	var base := StandardMaterial3D.new()
	base.albedo_color = Color(spec.base)
	base.roughness = 0.82
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(spec.accent)
	accent.roughness = 0.58
	var plinth := BoxMesh.new()
	plinth.size = Vector3(3.2,0.2,3.2)
	_add(root,plinth,base,Vector3(0,0.1,0))
	var size := Vector3(float(spec.size[0]),float(spec.size[1]),float(spec.size[2]))
	var column: PrimitiveMesh
	match str(spec.silhouette):
		"canopy", "arch":
			var cyl := CylinderMesh.new()
			cyl.top_radius = size.x * 0.45
			cyl.bottom_radius = size.x * 0.5
			cyl.height = size.y
			column = cyl
		"spire", "obelisk":
			var prism := CylinderMesh.new()
			prism.top_radius = size.x * 0.12
			prism.bottom_radius = size.x * 0.5
			prism.height = size.y
			prism.radial_segments = 4
			column = prism
		_:
			var box := BoxMesh.new()
			box.size = size
			column = box
	var columns := MultiMesh.new()
	columns.transform_format = MultiMesh.TRANSFORM_3D
	columns.mesh = column
	columns.instance_count = 4
	for i in range(4):
		columns.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(-1.05 if i%2==0 else 1.05,size.y*0.5+0.2,-1.05 if i<2 else 1.05)))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = columns
	instance.material_override = base
	root.add_child(instance)
	var cap := BoxMesh.new()
	cap.size = Vector3(3.2,0.28,3.2)
	if spec.silhouette in ["canopy","arch","bastion"]:
		_add(root,cap,accent,Vector3(0,size.y+0.34,0))
	else:
		var orb := SphereMesh.new()
		orb.radius = 0.45
		orb.height = 0.9
		_add(root,orb,accent,Vector3(0,1.0,0))
	var label := Label3D.new()
	label.text = str(spec.sign)
	label.font_size = 32
	label.pixel_size = 0.009
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(spec.accent)
	label.outline_size = 8
	label.position = Vector3(0,size.y+0.8,0)
	root.add_child(label)
	return root

static func _add(root:Node3D,mesh:Mesh,material:Material,position:Vector3)->void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = position
	root.add_child(node)
