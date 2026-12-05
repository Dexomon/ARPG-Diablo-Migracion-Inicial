extends RefCounted
## Original triangulated horizontal glyph meshes, unit scale along +Z.
static func _tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3)->void:
	st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
static func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
	_tri(st,a,b,c); _tri(st,a,c,d)
static func _ring(st:SurfaceTool,inner:float,outer:float,start:float,span:float,steps:int)->void:
	for i in range(steps):
		var x:=start+span*i/steps
		var y:=start+span*(i+1)/steps
		var a:=Vector3(sin(x),0,cos(x))
		var b:=Vector3(sin(y),0,cos(y))
		_quad(st,a*inner,b*inner,b*outer,a*outer)
static func _diamond(st:SurfaceTool,p:Vector3,r:float)->void:
	_quad(st,p+Vector3(-r,0,0),p+Vector3(0,0,r*1.5),p+Vector3(r,0,0),p+Vector3(0,0,-r*1.5))
static func _bar(st:SurfaceTool,a:Vector3,b:Vector3,w:float)->void:
	var side:Vector3=Vector3.UP.cross((b-a).normalized())*w
	_quad(st,a-side,b-side,b+side,a+side)
static func create(kind:String)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match kind:
		"melee":
			_ring(st,.52,1,-1.05,2.1,14)
			_ring(st,.35,.44,-.85,1.7,10)
		"projectile":
			_bar(st,Vector3(0,0,-.7),Vector3(0,0,.6),.10)
			_diamond(st,Vector3(0,0,.65),.22)
		"dash":
			for i in range(3):
				var z:= float(i)*.48-.5
				_bar(st,Vector3(-.5,0,z),Vector3(0,0,z+.35),.06)
				_bar(st,Vector3(.5,0,z),Vector3(0,0,z+.35),.06)
		"beam":
			for x in [-.18,.18]:
				_bar(st,Vector3(x,0,0),Vector3(x,0,2),.08)
			_diamond(st,Vector3(0,0,2),.30)
		"guard":
			_ring(st,.80,1.0,0,TAU,6)
			_ring(st,.65,.71,0,TAU,6)
		"heal":
			_ring(st,.78,.85,0,TAU,24)
			_bar(st,Vector3(-.52,0,0),Vector3(.52,0,0),.10)
			_bar(st,Vector3(0,0,-.52),Vector3(0,0,.52),.10)
		"summon":
			_ring(st,.78,.96,0,TAU,5)
			for i in range(5):
				var a:=TAU*i/5
				_diamond(st,Vector3(sin(a),0,cos(a))*.57,.12)
		"impact","critical","rupture":
			var count:= 6 if kind=="impact" else (10 if kind=="critical" else 4)
			for i in range(count):
				var a:=TAU*i/count
				_bar(st,Vector3(sin(a),0,cos(a))*.25,Vector3(sin(a),0,cos(a)),.055)
			if kind!="impact": _ring(st,.55,.65,0,TAU,count)
		"status","element":
			for i in range(6):
				var a:=TAU*i/6
				_diamond(st,Vector3(sin(a),0,cos(a))*.8,.12)
			_ring(st,.39,.48,0,TAU,6)
		"elite_warning","boss_warning":
			# Badge only, not a hazard shape: B's telegraph owns footprint.
			_diamond(st,Vector3.ZERO,.7)
			_ring(st,.88,1.0,0,TAU,4)
		"death":
			_ring(st,.28,.40,0,TAU,12)
			_ring(st,.65,.70,0,TAU,12)
		_:
			_ring(st,.84,1.0,0,TAU,32)
			_ring(st,.53,.59,0,TAU,32)
	st.generate_normals()
	return st.commit()
