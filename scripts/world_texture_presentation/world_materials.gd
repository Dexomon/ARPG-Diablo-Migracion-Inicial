extends RefCounted
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
## Read-only world presentation adapter. No mesh, layout, collision or gameplay mutation.
const ROOT := "res://assets/edran_world_textures/"
const BIOMES := ["forest","ash","frost","citadel","abyss"]
const SURFACES := ["bark","leaves","stone","wood","roof","plaster","ground"]
const ROWS := {
	"bark":["#64513b",.95,1.2],
	"leaves":["#496b36",.88,.9],
	"stone":["#77766d",.92,2.4],
	"wood":["#785338",.86,2.0],
	"roof":["#5b6066",.92,1.6],
	"plaster":["#a09377",.96,2.4],
	"forest_ground":["#566142",.98,3.0],
	"ash_ground":["#947445",.98,3.0],
	"frost_ground":["#92a9b5",.9,3.0],
	"citadel_ground":["#595765",.94,3.0],
	"abyss_ground":["#49363a",.94,3.0],
	"ash_stone":["#876b4c",.92,2.4],
	"frost_stone":["#728b91",.85,2.4],
	"citadel_stone":["#656274",.9,2.4],
	"abyss_stone":["#4b4048",.9,2.4]
}
var _textures:Dictionary={}
var _normals:Dictionary={}
var _shared:Dictionary={}
static func describe(surface:Variant,biome:Variant)->Dictionary:
	if not surface is String or not biome is String or surface not in SURFACES or biome not in BIOMES: return {}
	var id:String=surface
	if surface=="ground" or (surface=="stone" and biome!="forest"): id=biome+"_"+surface
	var row:Array=ROWS[id]
	return {"id":id,"surface":surface,"biome":biome,"path":ROOT+id+".png","fallback":row[0],"roughness":row[1],"tileMeters":row[2]}
static func all()->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for surface in SURFACES:
		for biome in BIOMES: out.append(describe(surface,biome))
	return out
func _texture(row:Dictionary,normal_map:bool=false)->Texture2D:
	var cache:Dictionary=_normals if normal_map else _textures
	if cache.has(row.id): return cache[row.id]
	var path:String=ROOT+"normals/"+row.id+".png" if normal_map else row.path
	var tex:Texture2D=null
	if ResourceLoader.exists(path):
		tex=load(path) as Texture2D
		if tex!=null:
			# Dynamically loaded PNGs may lack mip levels. Renormalize vectors
			# during downsampling, once per tile rather than once per mesh.
			var im:=tex.get_image()
			if im!=null and not im.has_mipmaps():
				if not im.is_compressed() or im.decompress()==OK:
					if im.generate_mipmaps(normal_map)==OK: tex=ImageTexture.create_from_image(im)
	cache[row.id]=tex
	return tex
func _build(row:Dictionary,detail:bool)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.roughness=row.roughness
	mat.metallic=0.0
	mat.texture_repeat=true
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.albedo_color=Color(row.fallback)
	if detail:
		var tex:=_texture(row)
		if tex!=null:
			mat.albedo_texture=tex
			mat.albedo_color=Color.WHITE
			var relief:=_texture(row,true)
			if relief!=null:
				mat.normal_enabled=true
				mat.normal_texture=relief
				Graphics.watch(mat)
	return mat
func resolve(surface:Variant,biome:Variant,detail:bool=true)->Dictionary:
	var row:=describe(surface,biome)
	if row.is_empty(): return {"available":false,"reason":"unknown_surface_or_biome"}
	var key:String=row.id+("/detail" if detail else "/flat")
	if not _shared.has(key): _shared[key]=_build(row,detail)
	var mat:StandardMaterial3D=_shared[key]
	var textured:=mat.albedo_texture!=null
	return row.merged({"available":true,"textured":textured,"reason":"" if textured else ("missing_texture" if detail else "flat_detail"),"material":mat})
func material_for_span(surface:Variant,biome:Variant,span_meters:Vector2,detail:bool=true)->Dictionary:
	# Caller specifies physical UV span; unit-square authored UV assumed.
	if not span_meters.is_finite() or span_meters.x<=0 or span_meters.y<=0 or span_meters.x>1024 or span_meters.y>1024: return {"available":false,"reason":"invalid_uv_span"}
	var row:=resolve(surface,biome,detail)
	if not row.available: return row
	# Per-span duplicate only when needed. Own/reuse this material, don't mutate shared one.
	var mat:StandardMaterial3D=row.material.duplicate()
	var uv:Vector2=span_meters/float(row.tileMeters)
	if mat.normal_enabled: Graphics.watch(mat)
	mat.uv1_scale=Vector3(uv.x,uv.y,1)
	row.material=mat
	row.uvScale=uv
	return row
func clear()->void:
	_textures.clear()
	_normals.clear()
	_shared.clear()
func inspection()->Dictionary:
	return {"normals":_normals.size(),"textures":_textures.size(),"materials":_shared.size(),"textureCap":ROWS.size(),"materialCap":ROWS.size()*2}
