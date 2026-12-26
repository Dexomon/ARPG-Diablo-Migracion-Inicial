extends RefCounted
## Visual preferences shared by the active scene and materials created after travel.
const GROUP := &"edran_graphics"
const VALUES := {
	"scale":[50,67,75,85,100,125,150],
	"msaa":[0,2,4,8],
	"shadows":[false,true],
	"relief":[false,true],
	"fog":[false,true],
	"bloom":[0,50,100,150],
	"flashes":[0,25,50,75,100],
	"brightness":[80,90,95,100,105,110,120],
	"contrast":[80,90,95,100,105,110,120],
	"saturation":[0,50,75,90,100,110,125]
}
const DEFAULTS := {
	"scale":100,"msaa":0,"shadows":true,"relief":true,"fog":true,"bloom":100,"flashes":100,
	"brightness":100,"contrast":100,"saturation":100
}
# Keep personal flash reduction, colour calibration, FPS and VSync across presets.
const PRESETS := {
	"Ligero":{"scale":67,"msaa":0,"shadows":false,"relief":false,"fog":false,"bloom":0,"density":0},
	"Equilibrado":{"scale":85,"msaa":0,"shadows":true,"relief":true,"fog":true,"bloom":50,"density":50},
	"Original":{"scale":100,"msaa":0,"shadows":true,"relief":true,"fog":true,"bloom":100,"density":100},
	"Alto":{"scale":100,"msaa":4,"shadows":true,"relief":true,"fog":true,"bloom":100,"density":100},
	"Ultra":{"scale":125,"msaa":4,"shadows":true,"relief":true,"fog":true,"bloom":100,"density":100}
}

static var flash_gain := 1.0
static var _relief := true
static var _materials: Array[WeakRef] = []

static func supports(key: String, value: Variant) -> bool:
	return VALUES.has(key) and typeof(value)==typeof(DEFAULTS[key]) and value in VALUES[key]

static func _set_relief(mat: Material) -> void:
	if mat is ShaderMaterial:
		mat.set_shader_parameter("flat_detail",not _relief)
	elif mat is StandardMaterial3D:
		mat.normal_scale = 0.78 if _relief else 0.0

static func _refresh_materials() -> void:
	for i in range(_materials.size()-1,-1,-1):
		var mat := _materials[i].get_ref() as Material
		if mat == null:
			_materials.remove_at(i)
		else:
			_set_relief(mat)

static func watch(mat: Material) -> void:
	# Never retain unloaded maps. Compact periodically even without menu edits.
	if _materials.size() % 64 == 63:
		_refresh_materials()
	_materials.append(weakref(mat))
	_set_relief(mat)

static func apply(tree: SceneTree, values: Dictionary) -> void:
	var vp := tree.root
	vp.scaling_3d_scale = float(values.scale) / 100.0
	match values.msaa:
		0: vp.msaa_3d = Viewport.MSAA_DISABLED
		2: vp.msaa_3d = Viewport.MSAA_2X
		4: vp.msaa_3d = Viewport.MSAA_4X
		8: vp.msaa_3d = Viewport.MSAA_8X
	flash_gain = float(values.flashes) / 100.0
	_relief = values.relief
	_refresh_materials()
	tree.call_group(GROUP,&"apply_graphics",values)

static func environment(env: Environment, values: Dictionary) -> void:
	# Take a snapshot of each biome's authored lighting once. Re-applying the
	# same settings or returning from a region must never compound intensity.
	if not env.has_meta(&"edran_glow"):
		env.set_meta(&"edran_glow",env.glow_intensity)
		env.set_meta(&"edran_glow_enabled",env.glow_enabled)
		env.set_meta(&"edran_fog",env.fog_enabled)
	env.glow_enabled = bool(env.get_meta(&"edran_glow_enabled")) and values.bloom > 0
	env.glow_intensity = float(env.get_meta(&"edran_glow")) * float(values.bloom) / 100.0
	env.fog_enabled = bool(env.get_meta(&"edran_fog")) and values.fog
	env.adjustment_brightness = float(values.brightness) / 100.0
	env.adjustment_contrast = float(values.contrast) / 100.0
	env.adjustment_saturation = float(values.saturation) / 100.0
	env.adjustment_enabled = values.brightness != 100 or values.contrast != 100 or values.saturation != 100
