extends SceneTree
const Layout = preload("res://scripts/presentation_v2/target_hud_layout/layout.gd")
func _initialize() -> void:
	for v in [Vector2(960,540),Vector2(1280,720),Vector2(1920,1080)]:
		for th in [85.0,110.0,145.0,190.0]:
			for oh in [82.0,120.0,170.0]:
				for ih in [80.0,130.0]:
					for sh in [82.0,105.0]:
						var p = Layout.plan(v,th,oh,ih,sh)
						assert(p.target.position.x >= 16)
						assert(p.target.end.x <= v.x-16)
						assert(p.streak.position.y >= p.target.end.y+8)
	assert(Layout.plan(Vector2.ZERO,85,82,80,82).is_empty())
	quit()
