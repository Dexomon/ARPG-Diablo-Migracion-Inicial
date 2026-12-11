extends RefCounted
# Measured panel sizes supplied by the caller, not guessed from strings.
static func plan(viewport: Vector2, target_height: float, objective_height: float, identity_height: float, streak_height: float) -> Dictionary:
	if not viewport.is_finite() or viewport.x < 320 or viewport.y < 240:
		return {}
	for v in [target_height,objective_height,identity_height,streak_height]:
		if not is_finite(v) or v < 0:
			return {}
	var w := viewport.x
	var center := minf(330.0,w-32.0)
	var x := floorf((w-center)*.5)
	var objective_x := w-16.0-294.0
	var compact := x < 16.0+210.0+8.0 or x+center+8.0 > objective_x
	var top := 16.0+maxf(identity_height,objective_height)+8.0 if compact else 14.0
	var streak_y := top+target_height+8.0
	return {"compact":compact,"target":Rect2(x,top,center,target_height),"streak":Rect2(x,streak_y,center,streak_height),"overflow":streak_y+streak_height>viewport.y-198.0}
