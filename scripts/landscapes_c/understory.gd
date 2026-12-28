extends RefCounted
## Low, non-interactive clusters on spare ground. One batch per species and sector.
const Library = preload("res://assets/edran_landscapes_c/understory.glb")
const Surface = preload("res://scripts/landscapes_c/understory.gdshader")
const Paths = preload("res://scripts/landscapes_c/paths.gd")
const SECTOR := 6
const SPECIES := {
	"rush":["fern","aster"], "meadow":["aster","fern"], "lilies":["sedge","fern"],
	"chips":["scree","lichen"], "tablets":["lichen","scree"], "straw":["agave","scree"],
	"rime":["quartz","scree"], "shards":["violet","scree"]
}
const LOCAL := {
	"c1":["scree","agave"], "m1":["scree","quartz"], "s1":["quartz","scree"],
	"m2":["scoria","scree"], "f3":["scoria","scree"], "c3":["lichen","sedge"],
	"m3":["scoria","scree"], "l4":["violet","scoria"]
}
const PLANTS := ["fern","aster","agave","sedge"]
static var _meshes := {}
static var _paint: ShaderMaterial

static func _warm() -> void:
	if not _meshes.is_empty(): return
	var source := Library.instantiate()
	for node in source.find_children("*","MeshInstance3D",true,false):
		_meshes[str(node.name)] = (node as MeshInstance3D).mesh
	source.free()
	_paint = ShaderMaterial.new()
	_paint.shader = Surface

## Cell-local seeds keep other clusters stable if a new prop reserves one cell.
## The same first few samples survive the smaller device budget.
static func plan(layout: Dictionary, size: float, verge: String, candidates: Array[Vector2i],
		mobile: bool) -> Dictionary:
	var lots := {}
	var species: Array = LOCAL.get(layout.zoneId,SPECIES[verge])
	var seed_base := int(layout.seed) ^ str(layout.zoneId).hash() ^ 0xCE73
	var rng := RandomNumberGenerator.new()
	for cell in candidates:
		rng.seed = seed_base ^ (cell.x * 73856093) ^ (cell.y * 19349663)
		var bank := Vector2.ZERO
		for step in Paths.STEPS:
			if not Paths.open(layout,cell+step):
				bank += Vector2(step)
		var edge := not bank.is_zero_approx()
		if rng.randf() > (0.94 if edge else 0.69): continue
		var key: String = species[0 if rng.randf() < 0.72 else 1]
		var sector := Vector2i(floori(float(cell.x)/SECTOR),floori(float(cell.y)/SECTOR))
		if not lots.has(sector): lots[sector] = {}
		if not lots[sector].has(key): lots[sector][key] = []
		var group: Array = lots[sector][key]
		var center := (Vector2(cell)+Vector2.ONE*0.5-Vector2(layout.width,layout.height)*0.5)*size
		var normal := bank.normalized() if edge else Vector2.from_angle(rng.randf()*TAU)
		var tangent := normal.orthogonal()
		var anchor := normal*rng.randf_range(0.16,0.29)*size
		var count := rng.randi_range(4,8)
		var start := rng.randf()*TAU
		var limit := size*0.5-0.68
		for i in mini(count,4 if mobile else 8):
			var angle := start+i*2.39996+rng.randf_range(-0.20,0.20)
			var spread := sqrt(float(i))*size*0.125
			var offset := anchor+(tangent*cos(angle)+normal*0.53*sin(angle))*spread
			if maxf(absf(offset.x),absf(offset.y))>limit: continue
			var pos := center+offset
			var scale_factor := rng.randf_range(0.75,1.15)*(1.0-0.045*i)
			var axis := Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3.ONE*scale_factor)
			var data := Color(rng.randf(),rng.randf(),rng.randf(),1.0 if key in PLANTS else 0.0)
			group.append([Transform3D(axis,Vector3(pos.x,0,pos.y)),data])
	return lots

static func install(parent: Node3D, lots: Dictionary, mobile: bool) -> Array[MultiMesh]:
	var batches: Array[MultiMesh] = []
	if lots.is_empty(): return batches
	_warm()
	for sector in lots:
		for key in lots[sector]:
			var items: Array = lots[sector][key]
			if items.is_empty(): continue
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.use_custom_data = true
			multi.mesh = _meshes[key]
			multi.instance_count = items.size()
			# Interleave clusters so reducing density leaves no bare strip.
			var rng := RandomNumberGenerator.new()
			rng.seed = str(key).hash() ^ sector.x ^ (sector.y << 16)
			var order := range(items.size())
			for i in range(order.size()-1,0,-1):
				var j := rng.randi_range(0,i)
				var tmp: int = order[i]
				order[i] = order[j]
				order[j] = tmp
			for i in items.size():
				var row: Array = items[order[i]]
				multi.set_instance_transform(i,row[0])
				multi.set_instance_custom_data(i,row[1])
			var patch := MultiMeshInstance3D.new()
			patch.name = "Understory_%s_%d_%d"%[key,sector.x,sector.y]
			patch.multimesh = multi
			patch.material_override = _paint
			patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			patch.visibility_range_end = 56.0 if mobile else 82.0
			patch.extra_cull_margin = 0.10
			parent.add_child(patch)
			batches.append(multi)
	return batches
