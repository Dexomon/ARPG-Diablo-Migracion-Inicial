extends RefCounted
## Produces independent resources only. Never finds or edits the live WorldEnvironment.
const Terrain=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
const ROOT="res://assets/edran_biome_lighting_v2/"
const PROFILES=["standard","low","contrast"]
const VARIANTS=["clear","overcast","dusk"]
var _data:Dictionary={}
var _terrain:=Terrain.new()
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-biome-lighting-1":
		for row in raw.rows: _data[row.id]=row
func describe(biome:String,variant:String="clear",profile:String="standard")->Dictionary:
	if profile not in PROFILES or variant not in VARIANTS: return {}
	var id:="light/"+biome+"/"+variant
	if not _data.has(id): return {}
	var row:Dictionary=_data[id].duplicate(true)
	row["profile"]=profile
	if profile=="contrast":
		row.ambientEnergy=.95
		row.sunEnergy=.65
		row.fog=0.0
		row.localLights=0
	elif profile=="low":
		row.localLights=0
		row.fog=0.0
	return row
func environment(biome:String,variant:String="clear",profile:String="standard")->Environment:
	var row:=describe(biome,variant,profile)
	if row.is_empty(): return null
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(row.sky).darkened(.55)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(row.ambient)
	env.ambient_light_energy=float(row.ambientEnergy)
	env.reflected_light_source=Environment.REFLECTED_SOURCE_DISABLED
	env.fog_enabled=float(row.fog)>0
	env.fog_light_color=Color(row.ambient)
	env.fog_density=float(row.fog)
	# No volumetric fog, GI, SSAO, bloom or renderer-specific screen effects.
	return env
func build_lights(biome:String,variant:String="clear",profile:String="standard",anchors:Array=[])->Node3D:
	var row:=describe(biome,variant,profile)
	if row.is_empty() or anchors.size()>int(row.localLights): return null
	for p in anchors:
		if not p is Vector3 or not p.is_finite(): return null
	var stage:=Node3D.new()
	var sun:=DirectionalLight3D.new()
	sun.light_color=Color(row.sun)
	sun.light_energy=float(row.sunEnergy)
	sun.rotation_degrees=Vector3(float(row.pitch),float(row.yaw),0)
	sun.shadow_enabled=false
	stage.add_child(sun)
	for p in anchors:
		var lamp:=OmniLight3D.new()
		lamp.position=p
		lamp.light_color=Color(row.sun)
		lamp.light_energy=.25
		lamp.omni_range=3.5
		lamp.shadow_enabled=false
		stage.add_child(lamp)
	stage.set_meta("report",{"directional":1,"local":anchors.size(),"shadowed":0,"profile":profile})
	return stage
func terrain(biome:String,surface:String,profile:String="standard")->Dictionary:
	if profile not in PROFILES: return {}
	return _terrain.resolve(biome,surface,"base",profile)
func clear()->void:
	_terrain.clear()
