extends SceneTree
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const Geometry=preload("res://scripts/equipment_presentation/geometry.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Gallery=preload("res://scenes/qa/equipment_presentation_weapons.tscn")
var checks:=0
var failures:=0
func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize() -> void: call_deferred("run")
func settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func run() -> void:
	var base_nodes:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.ROOT+"weapons/manifest.json"))
	var catalog:=Catalog.new()
	var stats:Array=[]
	var seen:Dictionary={}
	check(Catalog.all().size()==11,"eleven exact weapon models")
	var reference_path:="res://loot/catalog.gd"
	if ResourceLoader.exists(reference_path):
		var source:Script=load(reference_path)
		var bases:Array=source.BASES.filter(func(b): return b.slot=="arma")
		check(bases.size()==11,"real 040A Loot catalog")
		for b in bases:
			var row:=Catalog.describe(b.id,b.slot)
			check(row.name==b.name and row.classes==b.classes,"identity real "+b.id)
	else:
		print("NOTE 040A loot/catalog.gd absent in standalone base; run also on assembled tree")
	for row in Catalog.all():
		var id:String=row.baseId
		var ref:Dictionary=manifest.models[id]
		check(row.name==ref.name and row.classes==ref.classes,"manifest row")
		check(not seen.has(row.path),"unique slot")
		seen[row.path]=true
		check(FileAccess.get_sha256(row.path)==ref.sha256,"GLB hash "+id)
		check(FileAccess.get_sha256(row.previewPath)==ref.previewSha256,"preview hash "+id)
		var image:=load(row.previewPath) as Texture2D
		check(image!=null and image.get_size()==Vector2(240,240),"preview import")
		var t:=Time.get_ticks_usec()
		var model:=catalog.instantiate_model(id,"arma")
		check(model!=null,"GLB instance "+id)
		if model==null: continue
		root.add_child(model)
		var info:=Geometry.meshes(model,model)
		var dt:=Time.get_ticks_usec()-t
		check(info.has and info.instances==1 and info.triangles==int(ref.triangles),"exact triangle count "+id)
		check(info.materials.size()==int(ref.materialCount) and info.surfaces<=8,"material count")
		check(info.bounds.size.is_finite() and info.bounds.size.length()>.1,"finite geometry")
		var mins:=Vector3(ref.bounds[0][0],ref.bounds[0][1],ref.bounds[0][2])
		var maxs:=Vector3(ref.bounds[1][0],ref.bounds[1][1],ref.bounds[1][2])
		check(info.bounds.position.distance_to(mins)<.0001 and info.bounds.end.distance_to(maxs)<.0001,"bounds manifest "+id)
		check(model.position.is_zero_approx() and model.rotation.is_zero_approx() and model.scale.is_equal_approx(Vector3.ONE),"origin transform")
		check(info.bounds.grow(.001).has_point(Vector3.ZERO),"pivot at grip")
		check(info.triangles>=200 and info.triangles<=2500,"mesh budget")
		check(catalog.inspection().cached<=Catalog.CACHE_CAP,"cache cap")
		for cls in Classes.IDS:
			if cls in row.classes: check(Classes.valid(cls),"canonical id")
		stats.append({"id":id,"cpuLoadAndAuditUsec":dt,"triangles":info.triangles,"materials":info.materials.size(),"bounds":str(info.bounds)})
		model.free()
	for id in ["", "offhand","paladin","../arco","res://bad.glb","casco"]:
		check(Catalog.describe(id,"arma").is_empty() and not catalog.resolve(id,"arma").available,"unknown")
	check(not catalog.resolve("mandoble","casco").available,"slot mismatch")
	check(not catalog.resolve(null,"arma").available,"bad type")
	var copied:=Catalog.describe("mandoble","arma")
	copied.classes.clear()
	check(Catalog.describe("mandoble","arma").classes==["guerrero"],"copy")
	catalog.clear()
	check(catalog.inspection().cached==0,"cache clear")
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var view:=Gallery.instantiate()
		vp.add_child(view)
		await settle()
		for id in Catalog.WEAPON_IDS:
			check(view.select_base(id),"gallery select "+id)
			await process_frame
			var state:Dictionary=view.inspection()
			check(state.baseId==id and state.mesh and state.preview,"gallery actual resource "+id)
			check(view.rotate_model(45),"rotate")
			check(state.cache.cached<=6 and state.nodes==4,"bounded node/cache")
		vp.queue_free()
		await settle()
		check(not is_instance_valid(view),"gallery free")
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=base_nodes+3,"node teardown")
	print("WEAPON_CPU_HEADLESS ",JSON.stringify(stats)," staticBytes=",int(Performance.get_monitor(Performance.MEMORY_STATIC)))
	print("EQUIPMENT_WEAPONS ",checks-failures,"/",checks)
	quit(1 if failures else 0)
