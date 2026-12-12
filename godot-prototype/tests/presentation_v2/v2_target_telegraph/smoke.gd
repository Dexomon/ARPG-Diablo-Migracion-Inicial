extends SceneTree
const T=preload("res://scripts/presentation_v2/v2_target_telegraph/telegraph.gd")
func _initialize()->void:
	var failures:=0
	for biome in T.BACKGROUNDS:
		for kind in ["warning","flight","guardian"]:
			for reduced in [true,false]:
				var s:=T.style({"confirmed":true,"kind":kind,"visible":true,"windup":true},biome,reduced)
				if s.is_empty() or s.hitConfirmed or s.geometryConfirmed or s.blink:failures+=1;continue
				var label:=T.make_caption(s)
				if label==null:failures+=1
				else:label.free()
	if not T.style({"confirmed":false,"kind":"warning","windup":true},"forest",false).is_empty():failures+=1
	if not T.style({"confirmed":true,"kind":"warning","windup":false},"forest",false).is_empty():failures+=1
	quit(1 if failures else 0)
