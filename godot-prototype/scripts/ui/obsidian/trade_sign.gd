extends RefCounted
## All signs are cosmetic. Position is relative to an existing interaction label.
const Art = preload("res://scripts/ui/obsidian/gear_art.gd")
const MOTIFS := {"i1":"arma","mercader":"arma","mercader-shop":"arma",
	"i0":"martillo","herrero":"martillo","herrero-equipment":"martillo",
	"armero":"mandoble","joyero":"anillo","joyero-gems":"anillo"}

static func attach(parent: Node3D, key: String, label_position: Vector3, span: float) -> void:
	if not MOTIFS.has(key):
		return
	var tile := Art.tile(MOTIFS[key])
	var crest := Sprite3D.new()
	crest.name = "TradeMark_" + key
	crest.texture = tile.atlas
	crest.region_enabled = true
	crest.region_rect = tile.region
	crest.pixel_size = span / tile.region.size.x
	crest.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	crest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crest.visibility_range_end = 28
	crest.position = label_position + Vector3.UP * (span * .93)
	parent.add_child(crest)
