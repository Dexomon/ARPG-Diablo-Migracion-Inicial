extends HBoxContainer
const IDS := ["forest-rey-esqueleto","ash-matriarca-arana","frost-coloso-magma","citadel-senor-vacio","abyss-dragon-ancestral"]
const ROOT := "res://assets/edran_boss_phase_view_v2/"
var _icon: TextureRect
var _caption: Label
var _actor := ""
var _revision := -1
var _cache: Dictionary = {}
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon = TextureRect.new()
	_icon.custom_minimum_size = Vector2(40,40)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_caption = Label.new()
	_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	hide()
static func project(s: Dictionary) -> Dictionary:
	var phase = s.get("phase")
	var shield = s.get("shield")
	var maximum = s.get("shieldMax")
	if s.get("boss") != true or not phase is int or phase < 0 or phase > 4:
		return {}
	if not shield is int or not maximum is int or shield < 0 or maximum < shield:
		return {}
	if not s.get("windup") is bool or not s.get("name") is String or s.name.is_empty():
		return {}
	return {"name":s.name,"phase":"Fase %d"%phase if phase>0 else "", "shield":"Escudo %d / %d"%[shield,maximum] if shield>0 else "", "warning":"¡Aviso!" if s.windup else ""}
func consume(confirmed: bool, actor_id: String, guardian_id: String, revision: int, inspection_snapshot: Dictionary) -> bool:
	if not is_node_ready() or not confirmed or actor_id.is_empty() or not IDS.has(guardian_id) or revision < 0:
		return false
	if actor_id == _actor and revision <= _revision:
		return false
	var p := project(inspection_snapshot)
	if p.is_empty():
		return false
	if actor_id != _actor:
		clear()
	_actor = actor_id
	_revision = revision
	if not _cache.has(guardian_id):
		var path := ROOT + guardian_id + ".svg"
		_cache[guardian_id] = load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	_icon.texture = _cache[guardian_id]
	_icon.visible = _icon.texture != null
	var text := PackedStringArray()
	for key in ["name","phase","shield","warning"]:
		if not p[key].is_empty():
			text.append(p[key])
	_caption.text = " · ".join(text)
	tooltip_text = _caption.text
	show()
	return true
func clear() -> void:
	_actor = ""
	_revision = -1
	if is_instance_valid(_icon):
		_icon.texture = null
		_icon.hide()
	if is_instance_valid(_caption):
		_caption.text = ""
	tooltip_text = ""
	hide()
