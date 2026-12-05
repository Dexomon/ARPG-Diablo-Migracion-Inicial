extends SceneTree
const C:=preload("res://scripts/interior_kit/catalog.gd")
const V:=preload("res://scripts/interior_kit/view.gd")
const W:=preload("res://scripts/world_core/world_catalog.gd")
var count:=0
var fails:=0
func check(ok:bool,message:String)->void:
	count+=1
	if not ok: fails+=1;printerr("FAIL ",message)
func _initialize()->void: call_deferred("run")
func run()->void:
	var view:=V.new();root.add_child(view)
	var unrelated:=Node3D.new();view.add_child(unrelated)
	var kinds:Dictionary={}
	var rooms:=0
	var mesh_signatures:Dictionary={}
	for zone in W.list_zones():
		var specs:=C.list_for_zone(zone.id)
		check(not specs.is_empty(),"coverage")
		for spec in specs:
			rooms+=1;kinds[spec.kind]=true
			check(C.validate(spec),"catalog")
			for dimension in [4,6,12]:
				var room:=C.make_room(zone.id,spec.kind,dimension,dimension)
				for tile in [3.0,6.0,9.0]:
					var origin:=Vector3(-2,4,13)
					check(view.build(room,tile,origin),"build")
					var report:=view.inspection()
					check(report.room==room and report.origin==origin and report.tileSize==tile,"projection")
					check(report.meshCount==16 and report.lights==2 and report.triangles>0 and report.triangles<5000,"budget")
					var holder:Node3D=view.get_child(1)
					check(holder.position==origin,"origin")
					for child in holder.get_children():
						check(child is MeshInstance3D or child is OmniLight3D,"only visual")
						if child is MeshInstance3D:
							check(child.mesh is ArrayMesh and child.mesh.get_surface_count()==1,"array mesh")
							var arrays:Array=child.mesh.surface_get_arrays(0)
							var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
							var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
							var signature:=hash(verts)
							if not mesh_signatures.has(signature):
								mesh_signatures[signature]=true
								check(verts.size()==normals.size() and verts.size()%3==0,"mesh arrays")
								for i in range(0,verts.size(),3):
									check(verts[i].is_finite() and normals[i].is_finite() and normals[i].length()>0.9 and (verts[i+1]-verts[i]).cross(verts[i+2]-verts[i]).length()>0.000001,"triangle")
							var b:AABB=child.transform*child.mesh.get_aabb()
							check(b.is_finite() and b.position.x>=0 and b.position.z>=0 and b.position.y>=-0.001 and b.end.x<=room.width*tile and b.end.z<=room.height*tile and b.end.y<=tile,"bounded")
							check(b.end.x<=(room.width*0.5-0.5)*tile or b.position.x>=(room.width*0.5+0.5)*tile,"NS corridor")
							check(b.end.z<=(room.height*0.5-0.5)*tile or b.position.z>=(room.height*0.5+0.5)*tile,"EW corridor")
					check(view.build(room,tile,origin) and view.inspection()==report,"determinism")
					var invalid:=room.duplicate(true);invalid.width=4.0
					check(not view.build(invalid,tile,origin) and view.inspection()==report,"atomic invalid")
					report.room.clear()
					check(view.inspection().room==room,"copy")
					view.clear();check(view.inspection().is_empty() and view.get_child_count()==1,"clear")
	check(kinds.size()==10,"types")
	check(not view.build({},6,Vector3.ZERO),"bad room")
	check(not view.build(C.list_for_zone("town")[0],INF,Vector3.ZERO),"bad tile")
	check(not view.build(C.list_for_zone("town")[0],6,Vector3(NAN,0,0)),"bad origin")
	view.free()
	print("INTERIOR_KIT: ",count-fails,"/",count," | ",rooms," templates | ",kinds.size()," kinds")
	quit(int(fails>0))
