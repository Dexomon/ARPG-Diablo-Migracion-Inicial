extends RefCounted
## Temporary family-specific low-poly silhouettes. No hitbox, stats or AI changes.
## Meshes and materials shared; imported art always takes precedence.
static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

static func _mesh(kind: String) -> Mesh:
	if not _meshes.has(kind):
		match kind:
			"box": _meshes[kind]=BoxMesh.new()
			"cone":
				var cone:=CylinderMesh.new()
				cone.top_radius=0.0
				cone.bottom_radius=.5
				cone.height=1.0
				cone.radial_segments=8
				_meshes[kind]=cone
			_:
				var sphere:=SphereMesh.new()
				sphere.radius=.5
				sphere.height=1.0
				sphere.radial_segments=8
				sphere.rings=4
				_meshes[kind]=sphere
	return _meshes[kind]

static func _part(root: Node3D,kind: String,pos: Vector3,scale: Vector3,color: Color,rotation: Vector3=Vector3.ZERO) -> void:
	if not _materials.has(color):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=color
		mat.roughness=.9
		_materials[color]=mat
	var part:=MeshInstance3D.new()
	part.mesh=_mesh(kind)
	part.material_override=_materials[color]
	part.position=pos
	part.scale=scale
	part.rotation=rotation
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)

static func build(parent: Node3D,id: String,tint: Color) -> bool:
	var family:=id.get_slice("-",1)
	var root:=Node3D.new()
	root.name="FamilySilhouette"
	var dark:=tint.darkened(.30)
	var light:=tint.lightened(.22)
	match family:
		"wolf","wolfdark","frostwolf":
			_part(root,"sphere",Vector3(0,.60,0),Vector3(.53,.68,1.35),tint)
			_part(root,"sphere",Vector3(0,.84,.65),Vector3(.49,.52,.57),dark)
			_part(root,"box",Vector3(0,.73,.95),Vector3(.26,.21,.35),light)
			for side in [-1,1]:
				_part(root,"cone",Vector3(side*.16,1.14,.61),Vector3(.22,.35,.20),dark)
				for z in [-.42,.42]:
					_part(root,"box",Vector3(side*.20,.25,z),Vector3(.16,.50,.18),dark)
			_part(root,"cone",Vector3(0,.75,-.83),Vector3(.23,.58,.25),dark,Vector3(-1.0,0,0))
		"spider","scorp":
			_part(root,"sphere",Vector3(0,.34,-.22),Vector3(.69,.50,.87),tint)
			_part(root,"sphere",Vector3(0,.32,.35),Vector3(.45,.37,.48),dark)
			for side in [-1,1]:
				for k in range(4):
					_part(root,"box",Vector3(side*.45,.20,-.48+k*.28),Vector3(.65,.10,.12),dark,Vector3(0,0,side*.25))
			if family=="scorp":
				_part(root,"cone",Vector3(0,.83,-.56),Vector3(.25,.85,.24),light,Vector3(-.48,0,0))
				for side in [-1,1]: _part(root,"sphere",Vector3(side*.48,.31,.70),Vector3(.45,.24,.48),light)
		"bat","imp","lavaImp":
			_part(root,"sphere",Vector3(0,.82,0),Vector3(.38,.68,.43),tint)
			_part(root,"sphere",Vector3(0,1.15,.13),Vector3(.36,.35,.38),dark)
			for side in [-1,1]:
				_part(root,"box",Vector3(side*.47,.87,0),Vector3(.80,.10,.48),dark,Vector3(0,side*.25,side*.28))
				_part(root,"cone",Vector3(side*.13,1.41,.10),Vector3(.18,.34,.18),light)
			if family!="bat": _part(root,"cone",Vector3(0,.44,-.35),Vector3(.19,.48,.20),light,Vector3(-.8,0,0))
		"slime":
			_part(root,"sphere",Vector3(0,.31,0),Vector3(1.05,.62,.91),tint)
			_part(root,"sphere",Vector3(0,.64,.08),Vector3(.54,.51,.52),light)
		"ghost","wraith":
			_part(root,"cone",Vector3(0,.58,0),Vector3(.72,1.10,.60),tint,Vector3(PI,0,0))
			_part(root,"sphere",Vector3(0,1.20,.04),Vector3(.45,.49,.42),light)
			for side in [-1,1]: _part(root,"sphere",Vector3(side*.47,.88,.11),Vector3(.34,.20,.46),dark)
		"golem","ogre","treant":
			_part(root,"box",Vector3(0,.92,0),Vector3(.83,.80,.59),tint)
			_part(root,"box",Vector3(0,1.43,.03),Vector3(.44,.40,.42),light)
			for side in [-1,1]:
				_part(root,"box",Vector3(side*.59,.88,.05),Vector3(.38,.79,.37),dark)
				_part(root,"box",Vector3(side*.25,.30,0),Vector3(.36,.60,.42),dark)
				if family=="treant": _part(root,"cone",Vector3(side*.48,1.53,0),Vector3(.31,.75,.29),light,Vector3(0,0,-side*.55))
			if family=="golem": _part(root,"sphere",Vector3(0,.98,.33),Vector3(.32,.32,.16),light)
		"goblin","skeleton","archer","archerS","mage","cultist","ghoul","knight":
			_part(root,"box",Vector3(0,.93,0),Vector3(.48,.64,.30),tint)
			_part(root,"sphere",Vector3(0,1.40,.03),Vector3(.36,.40,.35),light)
			for side in [-1,1]:
				_part(root,"box",Vector3(side*.33,.92,.06),Vector3(.16,.55,.19),dark,Vector3(-.25,0,side*.18))
				_part(root,"box",Vector3(side*.14,.33,0),Vector3(.19,.66,.23),dark)
			match family:
				"mage","cultist":
					_part(root,"cone",Vector3(0,1.65,0),Vector3(.48,.50,.43),dark)
					_part(root,"box",Vector3(.48,.82,.16),Vector3(.09,1.55,.09),light)
					_part(root,"sphere",Vector3(.48,1.66,.16),Vector3(.22,.22,.22),tint.lightened(.40))
				"archer","archerS":
					for y in [-.32,.32]: _part(root,"box",Vector3(.46,1.0+y,.30),Vector3(.13,.65,.13),light,Vector3(0,0,y))
				"knight":
					_part(root,"box",Vector3(-.43,.87,.30),Vector3(.42,.66,.12),light)
					_part(root,"box",Vector3(.42,1.17,.24),Vector3(.12,.85,.10),light)
				"goblin":
					for side in [-1,1]: _part(root,"cone",Vector3(side*.26,1.42,0),Vector3(.20,.32,.20),dark,Vector3(0,0,-side*1.1))
				"ghoul":
					for side in [-1,1]: _part(root,"cone",Vector3(side*.33,.69,.35),Vector3(.16,.40,.17),light,Vector3(1.1,0,0))
		_:
			root.free()
			return false
	parent.add_child(root)
	return true
