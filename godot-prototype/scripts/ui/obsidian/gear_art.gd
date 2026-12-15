extends "res://scripts/ui/item_symbols.gd"
## Verified identities retain their own art. One shared region per base ID.
const SHEET = preload("res://assets/edran_obsidian_c/gear.png")
const ARMS = preload("res://assets/edran_obsidian_c/arms.png")
const RELICS = preload("res://assets/edran_obsidian_c/relics.png")
const CELLS := ["casco","pecho","guantes","botas","anillo","amuleto"]
const STEEL := ["mandoble","hacha","martillo","maza","daga","arco"]
const ARCANE := ["baculo","varita","guadana","garras","nudillos","arma"]
static var _icons := {}

static func tile(key: String) -> AtlasTexture:
	if _icons.has(key):
		return _icons[key]
	var sheet: Texture2D = SHEET
	var index := CELLS.find(key)
	if index < 0:
		sheet = ARMS
		index = STEEL.find(key)
	if index < 0:
		sheet = RELICS
		index = ARCANE.find(key)
	if index < 0:
		return null
	var patch := AtlasTexture.new()
	patch.atlas = sheet
	var extent := sheet.get_size() / Vector2(3,2)
	patch.region = Rect2(Vector2(index % 3, floori(index/3.0))*extent, extent)
	patch.filter_clip = true
	_icons[key] = patch
	return patch

func illustration(key: String) -> Texture2D:
	var patch := tile(key)
	return patch if patch != null else icon(key)

func item_icon(item: Dictionary, identity: Dictionary = {}) -> Texture2D:
	var key := str(item.get("baseId",item.get("base_id","")))
	if identity.get("unique") is Dictionary or identity.get("set") is Dictionary:
		return super.item_icon(item,identity)
	if key in CELLS or (item.get("slot")=="arma" and (key in STEEL or key in ARCANE)):
		return illustration(key)
	return super.item_icon(item,identity)
