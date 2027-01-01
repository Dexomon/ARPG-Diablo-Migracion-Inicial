extends Control
## Only the current focus. Local geometry, including when a co-op ally is targeted.
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const TITLES := {
	"line":"Disparo", "arc":"Barrido", "circle":"Área", "disk":"Golpe", "pulse":"Pulso"
}
const ACTIONS := {
	"line":"Al costado", "arc":"Salí del arco", "circle":"Salí del área",
	"disk":"Alejate", "pulse":"Alejate"
}
var _kind := ""
var _inside := false
var _tenth := 0
var _progress := 0
var _caption := ""
var _clock := ""

func _ready() -> void:
	custom_minimum_size = Vector2(0,26)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

static func project(data: Dictionary, point: Vector3) -> Dictionary:
	if not point.is_finite() or not data.get("windup",false): return {}
	if typeof(data.get("hp")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(data.hp) or data.hp<=0:
		return {}
	var cast: Variant = data.get("cast")
	if not cast is Dictionary: return {}
	for key in ["remaining","duration"]:
		if typeof(cast.get(key)) not in [TYPE_FLOAT,TYPE_INT]: return {}
	var remaining: float = cast.remaining
	var duration: float = cast.duration
	if not is_finite(remaining) or not is_finite(duration) or remaining<=0 or duration<remaining:
		return {}
	var plan: Variant = cast.get("plan")
	if not plan is Dictionary or plan.get("shape","") not in ["line","arc","circle","disk"]:
		return {}
	for key in ["origin","center","forward"]:
		if not plan.get(key) is Vector3 or not plan[key].is_finite(): return {}
	for key in ["range","radius"]:
		if typeof(plan.get(key)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(plan[key]) or plan[key]<0: return {}
	var kind: String = "pulse" if data.get("phasePulse",false) else plan.shape
	return {"kind":kind,"inside":Attacks.contains(plan,point),
		"tenths":maxi(1,ceili(remaining*10.0-1e-6)),
		"progress":clampi(floori((1.0-remaining/duration)*100.0),0,100)}

func set_snapshot(data: Dictionary, point: Vector3) -> void:
	var next := project(data,point)
	if next.is_empty():
		if visible:
			hide()
			_kind = ""
			_clock = ""
			_caption = ""
		return
	if visible and _kind==next.kind and _inside==next.inside and _tenth==next.tenths and _progress==next.progress:
		return
	if _kind!=next.kind or _inside!=next.inside:
		_kind = next.kind
		_inside = next.inside
		_caption = "%s · %s"%[TITLES[_kind],ACTIONS[_kind] if _inside else "Fuera de área"]
	if _tenth!=next.tenths or _clock.is_empty():
		_tenth = next.tenths
		_clock = ("%.1f s"%(_tenth*.1)).replace(".",",")
	_progress = next.progress
	show()
	queue_redraw()

func _draw() -> void:
	if _kind.is_empty(): return
	var ink := Color("#ffd189") if _inside else Color("#9ee0c8")
	var center := Vector2(12,11)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#341f18") if _inside else Color("#092620"))
	match _kind:
		"line":
			draw_line(center+Vector2(-7,0),center+Vector2(7,0),ink,2,true)
			draw_polyline(PackedVector2Array([center+Vector2(2,-4),center+Vector2(7,0),center+Vector2(2,4)]),ink,2,true)
		"arc":
			draw_arc(center+Vector2(0,5),11,PI*1.22,PI*1.78,14,ink,2,true)
			draw_circle(center+Vector2(0,5),2,ink)
		"disk":
			draw_circle(center,5,ink)
		"circle","pulse":
			draw_arc(center,7,0,TAU,24,ink,1.6,true)
			if _kind=="pulse": draw_arc(center,3,0,TAU,16,ink,1.6,true)
	var width := size.x-72.0
	var font_size := 13
	if Jade.BOLD.get_string_size(_caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width:
		font_size = 11
	draw_string(Jade.BOLD,Vector2(25,16),_caption,HORIZONTAL_ALIGNMENT_LEFT,width,font_size,ink)
	draw_string(Jade.BOLD,Vector2(size.x-47,16),_clock,HORIZONTAL_ALIGNMENT_RIGHT,43,13,Jade.WHITE)
	draw_rect(Rect2(0,size.y-3,size.x*_progress*.01,3),ink)
