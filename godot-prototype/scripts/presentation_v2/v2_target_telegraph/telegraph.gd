extends RefCounted
const Audit=preload("res://scripts/presentation_v2/v2_pack_lod_regression/audit.gd")
const BACKGROUNDS:={"forest":"#394d36","ash":"#78523f","frost":"#6c8896","citadel":"#4d5260","abyss":"#3d304e"}
const ACCENTS:={"warning":"#ffbc65","flight":"#81d9f0","guardian":"#e8a9f0"}
## DTO contains confirmation from A; never derives geometry, range, hit or damage.
static func style(dto:Dictionary,biome:String,reduced:bool)->Dictionary:
	if dto.get("confirmed")!=true or not BACKGROUNDS.has(biome) or dto.get("kind") not in ["warning","flight","guardian"]:return {}
	var kind:String=dto.kind
	if kind in ["warning","guardian"] and dto.get("windup")!=true:return {}
	if kind=="flight" and dto.get("visible")!=true:return {}
	var outline:=Audit.contrast_outline(Color(BACKGROUNDS[biome]))
	var label:="Proyectil" if kind=="flight" else ("Aviso del guardián" if kind=="guardian" else "Ataque anunciado")
	# A may provide localized attack label, but no position/radius is inferred.
	var caption=dto.get("attackLabel","")
	if caption is String and not caption.strip_edges().is_empty():label+=" · "+caption.substr(0,80)
	return {"label":label,"accent":Color(ACCENTS[kind]),"outline":outline,"reducedMotion":reduced,"blink":false,"geometryConfirmed":false,"hitConfirmed":false}
static func make_caption(s:Dictionary)->Label:
	if s.is_empty():return null
	var label:=Label.new()
	label.text=str(s.label)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",s.accent)
	# Contrasting outline and text are independent of particle intensity.
	label.add_theme_color_override("font_outline_color",s.outline)
	label.add_theme_constant_override("outline_size",5)
	return label
