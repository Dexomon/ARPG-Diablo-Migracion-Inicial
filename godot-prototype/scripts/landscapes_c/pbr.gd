extends RefCounted
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
## Two active texture sets per surface, shared by Godot's resource cache.
const ROOT := "res://assets/edran_landscapes_c/pbr/"
const SOILS := {"forest":"loam","ash":"sand","frost":"frost","citadel":"limestone","abyss":"basalt"}
const TRACKS := ["gravel","limestone","wood","limestone","wood","limestone"]
const REPEAT_METRES := {"loam":5.4,"sand":7.2,"frost":6.8,"limestone":4.6,"basalt":5.8,"wood":3.68,"gravel":4.2}

static func bind(mat: ShaderMaterial, zone: String, biome: String, trail: int, court: bool) -> void:
	Graphics.watch(mat)
	var soil: String = SOILS[biome]
	if court or zone in ["c0","l0","s0"]:
		soil = "limestone"
	elif zone in ["m0","c1","m2","f3","m3"]:
		soil = "basalt"
	var track: String = "limestone" if court else TRACKS[trail]
	if trail==0 and biome=="frost": track = "frost"
	for pair in [["bed",soil],["track",track]]:
		for channel in ["albedo","normal","orm"]:
			var path := ROOT+"%s_%s.png"%[pair[1],channel]
			var image := load(path) as Texture2D
			mat.set_shader_parameter("%s_%s"%[pair[0],channel],image)
	mat.set_shader_parameter("pbr_span",Vector2(REPEAT_METRES[soil],REPEAT_METRES[track]))
