extends RefCounted
## Per-arena touch state. Never change InputMap or release a physical key.
const DEAD_ZONE := .14
const SPRINT := .86
const BUFFER_MS := 220
const STICK_RADIUS := 104.0
const SKILLS := ["skill_1","skill_2","skill_3","skill_4","skill_5","skill_6"]
# Coordinates relative to the lower right, in logical units. Three columns and two rows above the main actions.
const COMBAT := {
	"attack":[88,86,62],"dodge":[214,81,49],"heal":[377,219,42],
	"skill_1":[82,209,46],"skill_2":[184,209,46],"skill_3":[286,209,46],
	"skill_4":[82,311,46],"skill_5":[184,311,46],"skill_6":[286,311,46]
}
var contacts := {}
var _pending := {}
var axis := Vector2.ZERO
var sprint := false
var base := Vector2.ZERO
var buttons := {}
var scale := 1.0
var area := Rect2()
var aim_point := Vector2.ZERO
var aim_until := -1

func layout(bounds: Rect2) -> void:
	reset()
	area = bounds
	scale = minf(bounds.size.x/1280.0,bounds.size.y/720.0)
	var near := bounds.end
	var center := bounds.get_center().x
	base = Vector2(bounds.position.x+154*scale,near.y-152*scale)
	buttons.clear()
	for key in COMBAT:
		var spec: Array = COMBAT[key]
		_circle(key,near-Vector2(spec[0],spec[1])*scale,spec[2])
	_circle("interact",near-Vector2(345,81)*scale,56)
	for i in 4:
		var at := Vector2(center+(i-1.5)*108*scale,near.y-157*scale)
		_button(["close_menu","inventory","skills_menu","world_map"][i],at,Vector2(100,63))
	_button("refuge",bounds.position+Vector2(121,152)*scale,Vector2(188,60))
	_button("back",bounds.position+Vector2(64,43)*scale,Vector2(112,60))

func _circle(key: String, center: Vector2, radius: float) -> void:
	_button(key,center,Vector2.ONE*2.0*radius)

func _button(key: String, center: Vector2, extent: Vector2) -> void:
	buttons[key] = Rect2(center-extent*scale*.5,extent*scale)

func hit(point: Vector2, enabled: Array) -> String:
	if "move" in enabled and point.distance_to(base)<=scale*134:
		return "move"
	for key in enabled:
		if not buttons.has(key): continue
		var rect: Rect2 = buttons[key]
		if not rect.has_point(point): continue
		if (COMBAT.has(key) or key=="interact") and point.distance_to(rect.get_center())>rect.size.x*.5: continue
		return key
	return ""

func begin(index: int, key: String, point: Vector2, now: int) -> void:
	if contacts.has(index) or contacts.values().has(key): return
	contacts[index] = key
	if key=="move":
		drag(index,point)
	else:
		_pending[key] = now+BUFFER_MS

func drag(index: int, point: Vector2) -> void:
	if contacts.get(index)!="move" or scale<=0: return
	var offset := (point-base)/(STICK_RADIUS*scale)
	var magnitude := offset.length()
	sprint = magnitude>=SPRINT
	axis = offset.normalized()*clampf((magnitude-DEAD_ZONE)/(SPRINT-DEAD_ZONE),0,1)

func finish(index: int, canceled: bool = false) -> void:
	if not contacts.has(index): return
	var key: String = contacts[index]
	contacts.erase(index)
	if key=="move":
		axis = Vector2.ZERO
		sprint = false
	if canceled: _pending.erase(key)

func held(key: String) -> bool:
	return contacts.values().has(key)

func take(key: String, now: int = -1) -> bool:
	if not _pending.has(key): return false
	var until: int = _pending[key]
	_pending.erase(key)
	return (Time.get_ticks_msec() if now<0 else now)<=until

func reset() -> void:
	contacts.clear()
	_pending.clear()
	axis = Vector2.ZERO
	sprint = false
	aim_until = -1
