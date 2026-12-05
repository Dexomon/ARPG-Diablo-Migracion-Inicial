extends RefCounted
## Hand-authored extrusion profiles and radial lofts. All coordinates normalized.
static func _triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3)->void:
	st.add_vertex(a);st.add_vertex(b);st.add_vertex(c)
static func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
	_triangle(st,a,b,c);_triangle(st,a,c,d)
static func _start()->SurfaceTool:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st
static func _finish(st:SurfaceTool)->ArrayMesh:
	st.generate_normals()
	return st.commit()
# Convex polygon in XY, extruded along Z; y from 0 to 1, x -0.5..0.5.
static func extrusion(poly:Array[Vector2])->ArrayMesh:
	var st:=_start()
	var n:=poly.size()
	for i in range(1,n-1):
		_triangle(st,Vector3(poly[0].x,poly[0].y,-0.5),Vector3(poly[i].x,poly[i].y,-0.5),Vector3(poly[i+1].x,poly[i+1].y,-0.5))
		_triangle(st,Vector3(poly[0].x,poly[0].y,0.5),Vector3(poly[i+1].x,poly[i+1].y,0.5),Vector3(poly[i].x,poly[i].y,0.5))
	for i in range(n):
		var a:=poly[i];var b:=poly[(i+1)%n]
		_quad(st,Vector3(a.x,a.y,-0.5),Vector3(a.x,a.y,0.5),Vector3(b.x,b.y,0.5),Vector3(b.x,b.y,-0.5))
	return _finish(st)
static func loft(rings:Array[Vector2],sides:int)->ArrayMesh:
	var st:=_start()
	for ring in range(rings.size()-1):
		for j in range(sides):
			var a:=TAU*j/sides;var b:=TAU*(j+1)/sides
			var low:=rings[ring];var high:=rings[ring+1]
			_quad(st,Vector3(cos(a)*low.x,low.y,sin(a)*low.x),Vector3(cos(b)*low.x,low.y,sin(b)*low.x),Vector3(cos(b)*high.x,high.y,sin(b)*high.x),Vector3(cos(a)*high.x,high.y,sin(a)*high.x))
	for j in range(sides):
		var a:=TAU*j/sides;var b:=TAU*(j+1)/sides
		var lo:=rings[0];var hi:=rings[-1]
		_triangle(st,Vector3(0,lo.y,0),Vector3(cos(b)*lo.x,lo.y,sin(b)*lo.x),Vector3(cos(a)*lo.x,lo.y,sin(a)*lo.x))
		_triangle(st,Vector3(0,hi.y,0),Vector3(cos(a)*hi.x,hi.y,sin(a)*hi.x),Vector3(cos(b)*hi.x,hi.y,sin(b)*hi.x))
	return _finish(st)
static func arch()->ArrayMesh:
	var st:=_start()
	for j in range(10):
		var a:=PI*j/10.0;var b:=PI*(j+1)/10.0
		var inner_a:=Vector2(cos(a)*0.34,0.38+sin(a)*0.48)
		var inner_b:=Vector2(cos(b)*0.34,0.38+sin(b)*0.48)
		var outer_a:=Vector2(cos(a)*0.5,0.38+sin(a)*0.62)
		var outer_b:=Vector2(cos(b)*0.5,0.38+sin(b)*0.62)
		var p:=[inner_a,outer_a,outer_b,inner_b]
		_quad(st,Vector3(p[0].x,p[0].y,-0.5),Vector3(p[1].x,p[1].y,-0.5),Vector3(p[2].x,p[2].y,-0.5),Vector3(p[3].x,p[3].y,-0.5))
		_quad(st,Vector3(p[3].x,p[3].y,0.5),Vector3(p[2].x,p[2].y,0.5),Vector3(p[1].x,p[1].y,0.5),Vector3(p[0].x,p[0].y,0.5))
		for edge in [0,2]:
			var u:Vector2=p[(edge+3)%4];var v:Vector2=p[edge]
			_quad(st,Vector3(u.x,u.y,-0.5),Vector3(v.x,v.y,-0.5),Vector3(v.x,v.y,0.5),Vector3(u.x,u.y,0.5))
	_box(st,Vector3(-0.5,0,-0.5),Vector3(-0.34,0.38,0.5))
	_box(st,Vector3(0.34,0,-0.5),Vector3(0.5,0.38,0.5))
	return _finish(st)
static func _box(st:SurfaceTool,lo:Vector3,hi:Vector3)->void:
	var a:=Vector3(lo.x,lo.y,lo.z);var b:=Vector3(hi.x,lo.y,lo.z)
	var c:=Vector3(hi.x,hi.y,lo.z);var d:=Vector3(lo.x,hi.y,lo.z)
	var e:=Vector3(lo.x,lo.y,hi.z);var f:=Vector3(hi.x,lo.y,hi.z)
	var g:=Vector3(hi.x,hi.y,hi.z);var h:=Vector3(lo.x,hi.y,hi.z)
	_quad(st,a,b,c,d);_quad(st,h,g,f,e)
	_quad(st,a,d,h,e);_quad(st,b,f,g,c)
	_quad(st,a,e,f,b);_quad(st,d,c,g,h)
static func shelf()->ArrayMesh:
	var st:=_start()
	_box(st,Vector3(-0.5,0,-0.48),Vector3(-0.39,1,0.48))
	_box(st,Vector3(0.39,0,-0.48),Vector3(0.5,1,0.48))
	for y in [0.1,0.49,0.88]:
		_box(st,Vector3(-0.39,y,-0.5),Vector3(0.39,y+0.08,0.5))
	return _finish(st)
static func profile(kind:String)->ArrayMesh:
	match kind:
		"shelf": return shelf()
		"table": return loft([Vector2(0.32,0),Vector2(0.19,0.12),Vector2(0.18,0.75),Vector2(0.5,0.82),Vector2(0.5,1)],8)
		"anvil": return loft([Vector2(0.38,0),Vector2(0.24,0.20),Vector2(0.19,0.57),Vector2(0.5,0.84),Vector2(0.42,1)],6)
		"chest": return extrusion([Vector2(-0.5,0),Vector2(0.5,0),Vector2(0.5,0.72),Vector2(0.26,1),Vector2(-0.26,1),Vector2(-0.5,0.72)])
		"column": return loft([Vector2(0.5,0),Vector2(0.5,0.12),Vector2(0.32,0.19),Vector2(0.29,0.78),Vector2(0.47,0.86),Vector2(0.47,1)],8)
		"vessel": return loft([Vector2(0.28,0),Vector2(0.48,0.24),Vector2(0.5,0.59),Vector2(0.26,0.82),Vector2(0.31,1)],7)
		"rock": return loft([Vector2(0.4,0),Vector2(0.5,0.21),Vector2(0.38,0.70),Vector2(0.1,1)],5)
		"arch": return arch()
		"gable": return extrusion([Vector2(-0.5,0),Vector2(0.5,0),Vector2(0.5,0.6),Vector2(0,1),Vector2(-0.5,0.6)])
		"plank": return extrusion([Vector2(-0.5,0.12),Vector2(-0.38,0),Vector2(0.38,0),Vector2(0.5,0.12),Vector2(0.5,0.88),Vector2(0.38,1),Vector2(-0.38,1),Vector2(-0.5,0.88)])
		_: return extrusion([Vector2(-0.5,0),Vector2(0.5,0),Vector2(0.5,0.83),Vector2(0.33,1),Vector2(-0.27,0.94),Vector2(-0.5,0.76)])
