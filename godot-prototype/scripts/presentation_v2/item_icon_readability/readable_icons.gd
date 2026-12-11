extends RefCounted
const Symbols=preload("res://scripts/ui/item_symbols.gd")
const SkinKit=preload("res://scripts/presentation_v2/service_skin/service_skin.gd")
const ROOT="res://assets/edran_item_icon_readability_v2/"
const SIZES=[16,24,32,48]
const MODES=["standard","contrast"]
var _rows:Dictionary={}
var _cache:Dictionary={}
var _symbols:=Symbols.new()
var _skin:=SkinKit.new()
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-readable-icons-1":
		for r in raw.rows: _rows[r.id]=r
func catalog()->Array:
	return _rows.values().duplicate(true)
func icon(id:String,mode:String="standard",size:int=24)->Texture2D:
	if not _rows.has(id) or mode not in MODES or size not in SIZES: return null
	var key:=id+"/"+mode+"/"+str(size)
	if _cache.has(key): return _cache[key]
	var image:=Image.new()
	var path:=ROOT+id+"_"+mode+".svg"
	var svg:=FileAccess.get_file_as_string(path)
	var tex:Texture2D
	if not svg.is_empty() and image.load_svg_from_string(svg,float(size)/64.0)==OK:
		tex=ImageTexture.create_from_image(image)
	else:
		var r:Dictionary=_rows[id]
		tex=Symbols._art(id)
		if tex==null and r.kind=="base":
			var slot:String=r.baseId if r.baseId in Symbols.SHAPES else "arma"
			tex=_symbols.icon(slot,r.baseId)
		if tex==null and r.kind=="resource":
			_skin.warmup()
			tex=_skin.icon(r.baseId)
	_cache[key]=tex
	return tex
func item_icon(item:Dictionary,identity:Dictionary,mode:String="standard",size:int=24)->Texture2D:
	# Verified special identity always takes precedence over alternate base silhouette.
	if identity.get("unique") is Dictionary or identity.get("set") is Dictionary:
		return _symbols.item_icon(item,identity)
	var id:="base_"+str(item.get("baseId",item.get("base_id","")))
	var tex:=icon(id,mode,size)
	return tex if tex!=null else _symbols.item_icon(item,identity)
func inspection()->Dictionary:
	return {"cached":_cache.size(),"cap":_rows.size()*MODES.size()*SIZES.size()}
func clear()->void:
	_cache.clear()
