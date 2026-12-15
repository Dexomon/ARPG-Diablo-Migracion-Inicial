extends SceneTree
const Detail = preload("res://scripts/world_detail/detail.gd")
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const View = preload("res://scripts/world/region_view.gd")
const Refuge = preload("res://scripts/world/refuge_view.gd")
var checks := 0
var failures := 0

func verify(value: bool, label: String) -> void:
	checks+=1
	if not value:
		failures+=1
		push_error("FAIL: "+label)

func _initialize() -> void: call_deferred("_run")

func _run() -> void:
	var models: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_world_detail/manifest.json"))
	verify(models.models.size()==11,"eleven art-kit assets")
	var triangles := 0
	for meta in models.models:
		var mesh := Detail.model_mesh(meta.file.trim_suffix(".glb"))
		verify(mesh != null,"imported "+meta.file)
		if mesh == null: continue
		var box := mesh.get_aabb()
		verify(box.size.x>0 and box.size.z>0 and box.size.y>0 and box.position.y>-.3,"feet and dimensions "+meta.file)
		var count := 0
		for i in range(mesh.get_surface_count()):
			var arrays := mesh.surface_get_arrays(i)
			count+=arrays[Mesh.ARRAY_INDEX].size()/3 if arrays[Mesh.ARRAY_INDEX]!=null else arrays[Mesh.ARRAY_VERTEX].size()/3
			verify(arrays[Mesh.ARRAY_COLOR]!=null and not arrays[Mesh.ARRAY_COLOR].is_empty(),"vertex material "+meta.file)
		verify(count==meta.triangles and count>100,"actual triangle count "+meta.file)
		triangles+=count
		print(meta.file,": ",count," triangles, ",box.size)
	var regions := 0
	var placements := 0
	var paths := 0
	for meta in Bridge.Catalog.list_regions():
		for seed in [713,1441]:
			var layout := Bridge.Generator.generate(meta.zoneId,seed,meta.minLevel,0)
			var roads := Detail.road_plan(layout)
			verify(not roads.is_empty() and roads==Detail.road_plan(layout),"stable roads "+meta.zoneId)
			var start := Vector2i(layout.entrance.x,layout.entrance.y)
			var visited := {start:true}
			var pending: Array[Vector2i] = [start]
			while not pending.is_empty():
				var c: Vector2i = pending.pop_back()
				for i in range(4):
					if (int(roads.get(c,0)) & (1<<i)) == 0: continue
					var dest: Vector2i = c+Detail.STEPS[i]
					verify(Detail._open(layout,dest),"road never passes solid tile")
					verify((int(roads.get(dest,0)) & (1<<((i+2)%4))) != 0,"reciprocal edge")
					if not visited.has(dest):
						visited[dest]=true
						pending.append(dest)
			verify(visited.size()==roads.size(),"all roads connected")
			for gate in layout.gates: verify(visited.has(Vector2i(gate.x,gate.y)),"road reaches "+gate.gateId)
			var art := Node3D.new()
			var tile_size := Bridge.Population.tile_size(meta.zoneId)
			var report := Detail.build(art,layout,tile_size,roads)
			verify(not report.is_empty() and report.borderCount>0 and report.groundCount>0,"actual models instantiated "+meta.zoneId)
			if not report.is_empty():
				verify(art.get_child_count()==report.batches,"sector batches")
				for child in art.get_children(): verify(child is MultiMeshInstance3D and child.multimesh.instance_count>0,"art only; no physics")
				var reserved := {}
				for p in layout.gates+layout.props+layout.spawns+[layout.entrance]: reserved[Vector2i(p.x,p.y)]=true
				for row in report.positions:
					if row.kind=="border": verify(not Detail._open(layout,row.cell),"border only solid")
					else: verify(Detail._open(layout,row.cell) and not reserved.has(row.cell) and not roads.has(row.cell),"ground props avoid reserved and roads")
				placements+=report.positions.size()
			art.free()
			regions+=1
			paths+=roads.size()
	var hub := Refuge.new()
	root.add_child(hub)
	verify(hub.detailed_objects==24,"four services, twelve homes and eight oaks in refuge")
	verify(hub._rings.size()==Refuge.LOCATIONS.size()-1 and not hub._rings.has("training") and Refuge.LOCATIONS.keys().all(func(id):return id=="training" or hub._rings.has(id)),"hub entrances retained")
	hub.free()
	print("WORLD_DETAIL: ",checks-failures,"/",checks,"; meshes=11; triangles=",triangles,"; layouts=",regions,"; road cells=",paths,"; placements=",placements)
	quit(1 if failures else 0)
