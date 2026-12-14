extends "res://scripts/ui/item_symbols.gd"
## Six base illustrations shared by shops and inventory. Keep verified set,
## unique and weapon icons. No slot guessing from localized strings.
const SHEET = preload("res://assets/edran_obsidian_c/gear.png")
const CELLS := ["casco","pecho","guantes","botas","anillo","amuleto"]
static var _icons := {}

func illustration(key: String) -> Texture2D:
	var index := CELLS.find(key)
	if index < 0:
		return icon(key)
	if not _icons.has(key):
		var patch := AtlasTexture.new()
		patch.atlas = SHEET
		var extent: Vector2 = SHEET.get_size() / Vector2(3,2)
		patch.region = Rect2(Vector2(index % 3, floori(index/3.0))*extent, extent)
		patch.filter_clip = true
		_icons[key] = patch
	return _icons[key]

func item_icon(item: Dictionary, identity: Dictionary = {}) -> Texture2D:
	var key := str(item.get("baseId",item.get("base_id","")))
	if key in CELLS and not (identity.get("unique") is Dictionary or identity.get("set") is Dictionary):
		return illustration(key)
	return super.item_icon(item,identity)
