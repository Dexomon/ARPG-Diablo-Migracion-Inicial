extends SceneTree
const V := preload("res://scripts/slice_landmark_view/view.gd")
const G := preload("res://scripts/region_core/region_generator.gd")
const RV := preload("res://scripts/region_core/region_validator.gd")
const W := preload("res://scripts/world_core/world_catalog.gd")
const DIRS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var checks:=0
var passed:=0
var layouts:=0
var pieces:=0
var ids:Dictionary={}
func check(ok:bool,label:String)->void:
	checks+=1
	if ok: passed+=1
	else: printerr("FAIL ",label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var view:=V.new()
	root.add_child(view)
	for gate in V.route():
		check(gate==W.get_gate(gate.from,gate.to),"real gate")
	for zone in ["f0","r0"]:
		for seed in [0,1,2,9,42,107,255,4294967295]:
			for difficulty in [0,3]:
				var l:=G.generate(zone,seed,12,difficulty)
				var frozen:=l.duplicate(true)
				var plan:=V.plan(l)
				check(not plan.is_empty() and plan==V.plan(l),"canonical deterministic")
				var options:={"origin":Vector3(-321,2,23),"tileSize":9 if zone=="f0" else 6,"protectedCells":[]}
				check(view.build(l,plan,options),"build")
				var r:=view.inspection()
				layouts+=1
				pieces+=r.meshes
				check(view.get_child_count()==1 and view.get_child(0).position==options.origin,"transform")
				check(r.meshes<=V.MAX_MESHES and r.lights<=V.MAX_LIGHTS and r.drawUpperBound<=V.MAX_DRAWS and r.triangles>0,"budget")
				check(r.uniqueMeshes<=9 and r.uniqueMaterials<=7,"resources bounded")
				for child in view.get_child(0).get_children():
					check(child is MeshInstance3D and child.mesh is ArrayMesh and child.get_child_count()==0 and child.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"mesh only")
				var blocked:Dictionary={}
				for p in r.pieces:
					ids[p.id]=true
					var fp: Rect2i=p.footprint
					var a: AABB=p.bounds
					var tile: float=r.tileSize
					check(a.position.x>=fp.position.x*tile-.001 and a.position.z>=fp.position.y*tile-.001 and a.end.x<=fp.end.x*tile+.001 and a.end.z<=fp.end.y*tile+.001 and a.position.y>=-.001 and a.end.y<=tile,"bounds")
					if p.id.begins_with("site/"):
						var center:=Vector2(fp.position)+Vector2(.5,.5)
						check((a.end.x<=(center.x-.19)*tile or a.position.x>=(center.x+.19)*tile) and (a.end.z<=(center.y-.19)*tile or a.position.z>=(center.y+.19)*tile),"central cross free")
					else:
						for y in range(fp.position.y,fp.end.y):
							for x in range(fp.position.x,fp.end.x): blocked[Vector2i(x,y)]=true
					for point in [l.entrance]+l.gates+l.spawns+l.props:
						check(not fp.has_point(Vector2i(point.x,point.y)),"canonical point protected")
				var visited:=_flood(l,blocked)
				for row in l.gates+plan.sites.placements+l.spawns:
					check(visited.has(Vector2i(row.x,row.y)),"reachable even if landmark footprint blocked")
				check(l==frozen and RV.validate(l),"layout unchanged")
				var child: Node=view.get_child(0)
				var mesh: Mesh=child.get_child(0).mesh
				check(view.build(l,plan,options) and not is_instance_valid(child) and view.get_child_count()==1,"rebuild frees old")
				check(view.get_child(0).get_child(0).mesh==mesh,"resource reuse")
				var first: String=r.pieces[0].id
				options.protectedCells=[r.pieces[0].footprint.position]
				check(view.build(l,plan,options) and first in view.inspection().omitted and first not in view.inspection().selected,"dynamic protected cell")
				var report:=view.inspection()
				report.selected.clear()
				check(report!=view.inspection(),"inspection copy")
				var invalid:=plan.duplicate(true)
				invalid.sites.placements[0].x=0
				var old:=view.inspection()
				check(not view.build(l,invalid,options) and view.inspection()==old,"tampered placement no mutation")
				options.tileSize=12
				check(not view.build(l,plan,options) and view.inspection()==old,"wrong scale")
				view.clear()
				check(view.get_child_count()==0 and view.inspection().is_empty(),"clear")
	check(V.plan(G.generate("c0",42,12,0)).is_empty(),"scope")
	check(ids.size()==9,"all pilot landmarks/sites rendered")
	view.queue_free()
	print("SLICE_LANDMARK: %d/%d | %d layouts | %d pieces | %d ids"%[passed,checks,layouts,pieces,ids.size()])
	quit(0 if passed==checks else 1)
func _flood(l:Dictionary,blocked:Dictionary)->Dictionary:
	var start:=Vector2i(l.entrance.x,l.entrance.y)
	var q:Array[Vector2i]=[start]
	var visited:Dictionary={start:true}
	var head:=0
	while head<q.size():
		var p:=q[head]
		head+=1
		for d in DIRS:
			var n:Vector2i=p+d
			if n.x<0 or n.x>=l.width or n.y<0 or n.y>=l.height or l.tiles[n.y][n.x]!=0 or blocked.has(n) or visited.has(n): continue
			visited[n]=true
			q.append(n)
	return visited
