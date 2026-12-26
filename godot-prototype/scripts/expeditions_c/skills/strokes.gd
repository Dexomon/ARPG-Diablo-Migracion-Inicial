extends MultiMeshInstance3D
## A single transparent batch of double-ended faceted strokes in world space.
## No billboards, dynamic lights, timers or individual particle nodes.
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
const RadiantStroke = preload("res://scripts/expeditions_c/skills/radiant_stroke.gdshader")
const LIMIT := 2048
const UP := Vector3.UP
var used := 0
var opacity := 1.0
var ink := Color.WHITE
var light := Color.WHITE
var view_x := Vector3.RIGHT
var view_y := Vector3.UP

func _ready() -> void:
	add_to_group(Graphics.GROUP)
	top_level = true
	global_transform = Transform3D.IDENTITY
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func apply_graphics(values: Dictionary) -> void:
	var dye := material_override as ShaderMaterial
	if dye != null:
		dye.set_shader_parameter("flash_gain",float(values.flashes)/100.0)

func _allocate() -> void:
	var shape := SurfaceTool.new()
	shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bright central ridge and a wider, more transparent veil. Negative and
	# positive Z are the endpoints. Each turn of the mesh is seen edge-on too.
	for layer in [1.95,1.0]:
		for i in 4:
			var a := i*PI*.5
			var b := a+PI*.5
			var p := Vector3(cos(a),sin(a),0)*float(layer)
			var q := Vector3(cos(b),sin(b),0)*float(layer)
			var alpha := .105 if layer>1 else .97
			var shade := 1.0 if i%2==0 else .78
			for vertex in [Vector3.FORWARD,p,q,Vector3.BACK,q,p]:
				shape.set_color(Color(shade,shade,shade,alpha))
				shape.add_vertex(vertex)
			# Thin continuous spine keeps consecutive segments joined. The
			# broad tapered silhouette of each accent remains visible.
			if layer==1.0:
				var a0 := Vector3.FORWARD*.87+p*.34
				var a1 := Vector3.BACK*.87+p*.34
				var b0 := Vector3.FORWARD*.87+q*.34
				var b1 := Vector3.BACK*.87+q*.34
				for vertex in [a0,a1,b0,a1,b1,b0]:
					shape.set_color(Color(.98,.98,.98,.82))
					shape.add_vertex(vertex)
	var dye := ShaderMaterial.new()
	dye.shader = RadiantStroke
	dye.set_shader_parameter("flash_gain",Graphics.flash_gain)
	material_override = dye
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = shape.commit()
	batch.instance_count = LIMIT
	batch.visible_instance_count = 0
	multimesh = batch

func start_frame() -> void:
	if multimesh==null: _allocate()
	used = 0
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		view_x = camera.global_basis.x.normalized()
		view_y = camera.global_basis.y.normalized()

func finish_frame() -> void:
	if multimesh != null: multimesh.visible_instance_count = used
	visible = used>0

func stroke(a: Vector3, b: Vector3, size: float, color: Color) -> void:
	if used>=LIMIT or size<=0 or opacity<=.005: return
	var axis := b-a
	if axis.length_squared()<.000001: return
	var z := axis.normalized()
	var x := (Vector3.RIGHT if absf(z.y)>.97 else UP).cross(z).normalized()
	var y := z.cross(x)
	var basis_3d := Basis(x*size,y*size,axis*.59)
	color.a *= opacity
	multimesh.set_instance_transform(used,Transform3D(basis_3d,(a+b)*.5))
	multimesh.set_instance_color(used,color)
	used += 1

static func radial(angle: float) -> Vector3:
	return Vector3(cos(angle),0,sin(angle))

func gem(at: Vector3, size: float, color: Color) -> void:
	stroke(at-UP*size,at+UP*size,size*.66,color)

func arc(at: Vector3, radius: float, angle: float, sweep: float, width: float, rise: float = 0, steps: int = 8) -> void:
	var a := at+radial(angle)*radius
	for i in steps:
		var u := (i+1.0)/steps
		var b := at+radial(angle+sweep*u)*radius+UP*rise*u
		stroke(a,b,width*(.3+u),ink.lerp(light,u*u))
		a=b

func seal(at: Vector3, size: float, look: Dictionary, progress: float = 1.0) -> void:
	var pairs: PackedVector2Array = look.lines
	var n := mini(pairs.size(),2*ceili(pairs.size()*.5*progress))
	for i in range(0,n,2):
		var a := pairs[i]*size
		var b := pairs[i+1]*size
		stroke(at+view_x*a.x+view_y*a.y,at+view_x*b.x+view_y*b.y,.049*size+.009,light)
	if look.rune>=0:
		for i in range(look.rune+1):
			gem(at+(view_x*(i-look.rune*.5)*.32-view_y*1.19)*size,size*.115,ink)

func fork(a: Vector3, b: Vector3, width: float, phase: float) -> void:
	var right := (b-a).normalized().cross(UP).normalized()
	if right.length_squared()<.01: right=Vector3.RIGHT
	var scale_jitter := minf(a.distance_to(b)*.12,.35)
	var p := a
	for i in range(1,9):
		var q := a.lerp(b,i/8.0)
		if i!=8: q += right*sin(i*31.7+phase)*scale_jitter+UP*absf(sin(i*3.72+phase))*scale_jitter
		stroke(p,q,width*1.9,ink)
		stroke(p,q,width*.65,light)
		if i==3 or i==6:
			var tip := q+(right*(1 if i==3 else -1)+UP*.5)*scale_jitter*1.7
			stroke(q,tip,width*.6,light)
		p=q
