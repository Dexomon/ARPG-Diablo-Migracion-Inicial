extends RefCounted
## Presentation settings only. A owns persistence, controls and confirmed event emission.
const ServiceSkin=preload("res://scripts/presentation_v2/service_skin/service_skin.gd")
const PRESETS={
	"standard":{"reducedMotion":false,"highContrast":false,"cosmeticRings":true,"flash":true,"shake":true,"uiScale":1.0,"textScale":1.0,"showNames":true,"quality":"standard","spatialAudio":true},
	"reduced":{"reducedMotion":true,"highContrast":false,"cosmeticRings":false,"flash":false,"shake":false,"uiScale":1.0,"textScale":1.0,"showNames":true,"quality":"low","spatialAudio":true},
	"high_contrast":{"reducedMotion":true,"highContrast":true,"cosmeticRings":false,"flash":false,"shake":false,"uiScale":1.25,"textScale":1.25,"showNames":true,"quality":"standard","spatialAudio":true},
	"large_text":{"reducedMotion":true,"highContrast":true,"cosmeticRings":false,"flash":false,"shake":false,"uiScale":1.5,"textScale":1.5,"showNames":true,"quality":"standard","spatialAudio":true}}
const SCALES=[1.0,1.25,1.5]
const SIGNALS={
	"critical":{"text":"CRÍTICO","symbol":"!"},
	"rupture":{"text":"RUPTURA","symbol":"!"},
	"elite_warning":{"text":"AVISO ÉLITE","symbol":"!"},
	"boss_warning":{"text":"AVISO JEFE","symbol":"!"},
	"heal":{"text":"CURACIÓN","symbol":"+"},
	"guard":{"text":"GUARDIA","symbol":"◇"},
	"loot_common":{"text":"BOTÍN","symbol":"◇"},
	"loot_magic":{"text":"BOTÍN POCO COMÚN","symbol":"◇"},
	"loot_rare":{"text":"BOTÍN ÉPICO","symbol":"◇"},
	"loot_legendary":{"text":"BOTÍN ESPECIAL","symbol":"◇"},
	"loot_set":{"text":"BOTÍN DE CONJUNTO","symbol":"◇"}}
var _settings:Dictionary=PRESETS.standard.duplicate()
var _skin:=ServiceSkin.new()
var _contrast_themes:Dictionary={}
func preset(id:String)->bool:
	if not PRESETS.has(id): return false
	_settings=PRESETS[id].duplicate()
	return true
func configure(patch:Dictionary)->bool:
	var next:=_settings.duplicate()
	for key in patch:
		if not next.has(key): return false
		var value:Variant=patch[key]
		if key in ["uiScale","textScale"]:
			if not (value is int or value is float) or not is_finite(float(value)) or float(value) not in SCALES: return false
			next[key]=float(value)
		elif key=="quality":
			if not value is String or value not in ["low","standard","high"]: return false
			next[key]=value
		else:
			if not value is bool: return false
			next[key]=value
	_settings=next
	return true
func settings()->Dictionary:
	return _settings.duplicate()
func patches()->Dictionary:
	var s:=_settings
	var reduced:bool=s.reducedMotion
	var max_fx:=12 if s.quality=="low" else (24 if s.quality=="standard" else 32)
	var voices:=8 if s.quality=="low" else (13 if s.quality=="standard" else 16)
	return {
		"effects":{"maxEffects":max_fx,"reducedMotion":reduced,"flash":s.flash and not reduced,"shake":s.shake and not reduced},
		"skillEffects":{"maxEffects":mini(24,max_fx),"maxWarnings":8,"reducedMotion":reduced,"flash":s.flash and not reduced},
		"audio":{"maxVoices":voices,"spatial":s.spatialAudio},
		"loot":{"quality":s.quality,"showNames":s.showNames,"highContrast":s.highContrast,"reducedMotion":reduced},
		"local":{"reducedMotion":reduced,"cosmeticRings":s.cosmeticRings and not reduced,"highContrast":s.highContrast,"textScale":s.textScale},
		"ui":{"scale":s.uiScale,"highContrast":s.highContrast},
		"terrain":"contrast" if s.highContrast else ("low" if s.quality=="low" else "standard")}
func describe_signal(event:Dictionary)->Dictionary:
	# Describe one existing confirmed signal; never emit a new event or infer effect.
	var id:Variant=event.get("id")
	var kind:Variant=event.get("kind")
	var confirmed:Variant=event.get("confirmed",false)
	if not id is String or id.is_empty() or id.length()>128 or not kind is String or not SIGNALS.has(kind) or not confirmed is bool or not confirmed: return {}
	return SIGNALS[kind].duplicate().merged({"id":id,"kind":kind,"colorIndependent":true,"highContrast":_settings.highContrast},true)
func _box(bg:Color,edge:Color,width:int,scale_factor:float)->StyleBoxFlat:
	var b:=StyleBoxFlat.new()
	b.bg_color=bg
	b.border_color=edge
	b.set_border_width_all(width)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: b.set_content_margin(side,12*scale_factor)
	return b
func service_theme()->Theme:
	var scale_factor:float=_settings.uiScale
	var original:=_skin.theme(scale_factor)
	if not _settings.highContrast: return original
	if _contrast_themes.has(scale_factor): return _contrast_themes[scale_factor]
	var t:=original.duplicate() as Theme
	var white:=Color("#ffffff")
	var edge:=Color("#ffd780")
	for type in ["Button","OptionButton","CheckButton"]:
		t.set_stylebox("normal",type,_box(Color("#121212"),white,2,scale_factor))
		t.set_stylebox("hover",type,_box(Color("#2d2d2d"),edge,2,scale_factor))
		t.set_stylebox("pressed",type,_box(Color("#383020"),edge,3,scale_factor))
		t.set_stylebox("disabled",type,_box(Color("#191919"),Color("#8c8c8c"),2,scale_factor))
		t.set_stylebox("focus",type,_box(Color.TRANSPARENT,edge,3,scale_factor))
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			t.set_color(state,type,white)
		t.set_color("font_disabled_color",type,Color("#bdbdbd"))
	t.set_stylebox("panel","PanelContainer",_box(Color("#121212"),white,2,scale_factor))
	t.set_stylebox("panel","ItemList",_box(Color("#121212"),white,2,scale_factor))
	t.set_stylebox("selected","ItemList",_box(Color("#383020"),edge,2,scale_factor))
	t.set_stylebox("selected_focus","ItemList",_box(Color.TRANSPARENT,edge,3,scale_factor))
	t.set_color("font_color","ItemList",white)
	t.set_color("font_selected_color","ItemList",white)
	t.set_color("font_color","Label",white)
	_contrast_themes[scale_factor]=t
	return t
func icon(id:String)->Texture2D:
	return _skin.icon(id)
