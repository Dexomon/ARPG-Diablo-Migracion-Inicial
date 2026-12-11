extends RefCounted
## Shared presentation materials; metre UVs, no physics or world geometry.
const ROOT="res://assets/edran_terrain_materials_v2/"
const SOURCE="res://assets/edran_world_textures/"
const PROFILES=["standard","low","contrast"]
const CAP=120
var _data:Dictionary={}
var _textures:Dictionary={}
var _cache:Dictionary={}
func _init()->void:
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-terrain-materials-2": _data=d
func describe(biome:String,surface:String,variant:String="base",profile:String="standard")->Dictionary:
	if profile not in PROFILES: return {}
	var row:Dictionary=_data.get("rows",{}).get(biome+"/"+surface+"/"+variant,{})
	if row.is_empty(): return {}
	return row.duplicate(true).merged({"profile":profile},true)
func resolve(biome:String,surface:String,variant:String="base",profile:String="standard")->Dictionary:
	var row:=describe(biome,surface,variant,profile)
	if row.is_empty(): return {}
	var key:=biome+"/"+surface+"/"+variant+"/"+profile
	if not _cache.has(key):
		if _cache.size()>=CAP: return {}
		var mat:=StandardMaterial3D.new()
		mat.roughness=float(row.roughness)
		mat.texture_repeat=true
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.uv1_scale=Vector3.ONE/float(row.tileMeters)
		var texture:Texture2D
		if profile=="standard":
			var tex:String=row.texture
			if not _textures.has(tex):
				var path:String=SOURCE+tex+".png"
				_textures[tex]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
			texture=_textures[tex]
		mat.albedo_texture=texture
		mat.albedo_color=Color(row.tint) if texture!=null else Color(row.flat)
		if profile=="contrast":
			# Static contrast cues, no flashing, no route or hazard implication.
			mat.albedo_color=Color(row.flat).lightened(.24) if surface=="path" else Color(row.flat).darkened(.20)
			mat.roughness=1.0
		_cache[key]=mat
	var material:StandardMaterial3D=_cache[key]
	return row.merged({"material":material,"textured":material.albedo_texture!=null,"fallback":profile=="standard" and material.albedo_texture==null},true)
func warmup(profile:String="standard")->bool:
	if profile not in PROFILES or _data.is_empty(): return false
	for id in _data.rows:
		var row:Dictionary=_data.rows[id]
		if resolve(row.biome,row.surface,row.variant,profile).is_empty(): return false
	return true
func inspection()->Dictionary:
	return {"materials":_cache.size(),"textures":_textures.size(),"cap":CAP,"textureCap":10,"mipmapsRequested":true}
func clear()->void:
	_cache.clear()
	_textures.clear()
