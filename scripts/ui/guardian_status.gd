extends HBoxContainer
## Read-only confirmed regional guardian state. No phase calculation or timers.
const ROOT="res://assets/edran_boss_phase_view_v2/"
const IDS=["forest-rey-esqueleto","ash-matriarca-arana","frost-coloso-magma","citadel-senor-vacio","abyss-dragon-ancestral"]
var _icon:TextureRect
var _label:Label
var _cache:Dictionary={}
var _key:Array=[]
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation",4)
	_icon=TextureRect.new()
	_icon.custom_minimum_size=Vector2(24,24)
	_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_label=Label.new()
	_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_label.add_theme_font_size_override("font_size",12)
	_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	hide()

func set_snapshot(info:Dictionary)->void:
	var id:=str(info.get("guardianId",""))
	var phase:=int(info.get("phase",0))
	var active:bool=info.get("boss",false) and float(info.get("hp",0))>0 and id in IDS and phase>=1 and phase<=4
	var warning:bool=info.get("windup",false)
	var pulse:bool=warning and info.get("phasePulse",false)
	var shield:bool=float(info.get("shield",0))>0
	var key:Array=[id,phase,warning,pulse,shield] if active else []
	if key==_key:return
	_key=key
	visible=active
	if not active:
		_icon.texture=null
		_label.text=""
		tooltip_text=""
		return
	if not _cache.has(id):
		var path:=ROOT+id+".svg"
		_cache[id]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	_icon.texture=_cache[id]
	_icon.visible=_icon.texture!=null
	var caption:="Fase %d/4"%phase
	if pulse:caption+=" · ¡Pulso!"
	elif warning:caption+=" · ¡Ataque!"
	if shield:caption+=" · Escudo"
	_label.text=caption
	tooltip_text=caption
	_label.add_theme_color_override("font_color",Color("#efae79") if warning else Color("#dfc5f7"))

func inspection()->Dictionary:
	return {"key":_key.duplicate(),"caption":_label.text,"loaded":_icon.texture!=null,"cached":_cache.size(),"visible":visible}
