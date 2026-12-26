extends SceneTree
const Kit=preload("res://scripts/world_texture_presentation/world_materials.gd")
const Demo=preload("res://scenes/qa/world_texture_demo.tscn")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void: call_deferred("run")
func settle()->void:
	await process_frame
	await process_frame
	await process_frame
func run()->void:
	var start:=Time.get_ticks_usec()
	var base_nodes:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var kit:=Kit.new()
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Kit.ROOT+"manifest.json"))
	var hashes:Dictionary={}
	check(Kit.all().size()==35,"7 surfaces x 5 biomes")
	for row in Kit.all():
		var rec:Dictionary=manifest.textures[row.id]
		check(row.tileMeters==rec.tileMeters and row.roughness==rec.roughness and row.fallback==rec.fallback,"manifest mapping")
		var result:=kit.resolve(row.surface,row.biome)
		check(result.available and result.textured and result.reason=="","actual texture")
		var mat:StandardMaterial3D=result.material
		check(mat.normal_enabled and mat.normal_texture!=null,"normal bound")
		if mat.normal_texture!=null:
			check(mat.normal_texture.get_size()==Vector2(512,512),"normal resolution")
			check(mat.normal_texture.get_image().has_mipmaps(),"normal mipmaps")
		check(mat.albedo_texture.get_width()==256 and mat.albedo_texture.get_height()==256,"import size")
		check(mat.albedo_color==Color.WHITE and mat.texture_repeat and mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC,"repeat/filter/albedo")
		check(absf(mat.roughness-row.roughness)<.0001 and mat.metallic==0.0,"surface response")
		check(mat.albedo_texture.get_image().has_mipmaps(),"mipmaps active")
		check(kit.resolve(row.surface,row.biome).material==mat,"shared identity")
		if not hashes.has(row.id):
			var sha:=FileAccess.get_sha256(row.path)
			check(sha==rec.sha256,"actual file SHA")
			hashes[row.id]=sha
			var im:=mat.albedo_texture.get_image()
			for i in range(256):
				check(im.get_pixel(i,0).is_equal_approx(im.get_pixel(i,255)),"vertical edge")
				check(im.get_pixel(0,i).is_equal_approx(im.get_pixel(255,i)),"horizontal edge")
		var span:=Vector2(row.tileMeters*3,row.tileMeters*2)
		var tiled:=kit.material_for_span(row.surface,row.biome,span)
		check(tiled.material!=mat and tiled.material.albedo_texture==mat.albedo_texture,"own scaled material, same texture")
		check(tiled.material.normal_texture==mat.normal_texture,"reuse normal across spans")
		check(tiled.material.uv1_scale.is_equal_approx(Vector3(3,2,1)) and mat.uv1_scale==Vector3.ONE,"UV authored in metres")
		var flat:=kit.resolve(row.surface,row.biome,false)
		check(not flat.material.normal_enabled and flat.material.normal_texture==null,"flat has no normal")
		check(flat.available and not flat.textured and flat.reason=="flat_detail","flat LOD")
		check(flat.material.albedo_color==Color(row.fallback) and flat.material.albedo_texture==null,"flat palette")
	check(hashes.size()==15,"15 real maps")
	check(kit.inspection().normals==15 and kit.inspection().textures==15 and kit.inspection().materials==30,"bounded cache")
	for surface in ["", "res://bark.png","tree","../roof"]:
		check(not kit.resolve(surface,"forest").available,"reject surface")
	for biome in ["","volcano","res://forest"]:
		check(not kit.resolve("ground",biome).available,"reject biome")
	check(not kit.resolve(null,"forest").available,"reject type")
	for span in [Vector2.ZERO,Vector2(-1,2),Vector2(NAN,2),Vector2(INF,1),Vector2(2048,1)]:
		check(not kit.material_for_span("ground","forest",span).available,"reject span")
	var setup:=Time.get_ticks_usec()-start
	kit.clear()
	check(kit.inspection().normals==0 and kit.inspection().textures==0 and kit.inspection().materials==0,"clear")
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		root.add_child(vp)
		var demo:=Demo.instantiate()
		vp.add_child(demo)
		await settle()
		var area:=Rect2(Vector2.ZERO,Vector2(dims))
		for b in Kit.BIOMES:
			check(demo.select_biome(b),"demo biome")
			await process_frame
			var state:Dictionary=demo.inspection()
			check(area.encloses(state.biomeRect) and area.encloses(state.detailRect),"controls visible")
			for s in Kit.SURFACES:
				check(state.samples[s].id==Kit.describe(s,b).id and state.samples[s].textured,"live mesh material")
			demo.set_detail(false)
			check(not demo.inspection().samples.ground.textured,"flat actual")
			demo.set_detail(true)
		vp.queue_free()
		await settle()
		check(not is_instance_valid(demo),"demo release")
		check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))<=base_nodes+3,"node teardown")
	print("WORLD_TEXTURE_CPU ",setup," usec (all textures, materials, assertions), memory ",int(Performance.get_monitor(Performance.MEMORY_STATIC))," bytes")
	print("WORLD_MATERIALS ",checks-failures,"/",checks)
	quit(1 if failures else 0)
