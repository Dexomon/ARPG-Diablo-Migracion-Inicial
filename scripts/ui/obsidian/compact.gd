extends RefCounted
## Inventory, character sheet and skills use denser grids than the service pages.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Base = preload("res://scripts/ui/hud_theme.gd")
const INK := Jade.TILE
const PANEL := Jade.GLASS
const BRONZE := Jade.GOLD
const TEXT := Jade.WHITE
const MUTED := Jade.SOFT

static func frame(color: Color = PANEL, edge: Color = Jade.LINE, padding: int = 10) -> StyleBoxFlat:
	return Jade.box(color,edge,padding)

static func label(value: String, size: int = 15, color: Color = TEXT) -> Label:
	var control := Base.label(value,size,color)
	if size >= 17:
		control.add_theme_font_override("font",Jade.BOLD)
	return control

static func fit_centered(panel: Control, maximum: Vector2) -> void:
	Base.fit_centered(panel,maximum)
