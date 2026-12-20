extends RefCounted
## Opt-in presentation only: host supplies active-zone actors and confirmed
## target/warnings. Does not select enemies, modify FX, or alter gameplay.
const DEFAULT_LABEL := Vector2(136, 30)
const MAX_OPTIONAL := 12
static func capture(actors: Array, camera: Camera3D, selected_id: int, warnings: Dictionary, pack_ids: Dictionary = {}) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not is_instance_valid(camera) or not camera.is_inside_tree():
		return rows
	for actor in actors:
		if not is_instance_valid(actor) or not actor is Node3D or not actor.is_inside_tree() or actor.is_queued_for_deletion() or not actor.has_method("inspection"):
			continue
		if actor.has_method("region_dormant") and actor.region_dormant():
			continue
		var info: Variant = actor.call("inspection")
		if not info is Dictionary or not _alive(info):
			continue
		var id: int = actor.get_instance_id()
		var point: Vector3 = actor.global_position + Vector3.UP * (2.8 if info.get("boss") == true else 1.9)
		var projected: Variant=null
		if not camera.is_position_behind(point):
			var screen:=camera.unproject_position(point)
			if screen.is_finite():projected=screen
		var row := {"id":id,"position":projected,"info":info.duplicate(true),"selected":id == selected_id}
		if pack_ids.has(id) and pack_ids[id] is String and not pack_ids[id].is_empty():
			row.packId=pack_ids[id]
		if warnings.has(id) and warnings[id] is Dictionary:
			row.warning=warnings[id].duplicate(true)
		rows.append(row)
	return rows

static func _alive(info: Dictionary) -> bool:
	var hp: Variant=info.get("hp")
	var maximum: Variant=info.get("maxHp")
	return (hp is int or hp is float) and (maximum is int or maximum is float) and is_finite(hp) and is_finite(maximum) and hp>0 and maximum>=hp

static func _priority(row: Dictionary) -> int:
	if row.get("selected") == true: return 0
	var info: Dictionary = row.info
	if info.get("boss") == true or not str(info.get("guardianId","")).is_empty(): return 1
	if info.get("windup") == true or not row.get("warning",{}).is_empty(): return 2
	if info.get("archetype") == "élite" or info.get("leader") == true: return 3
	return 4

## Accept only optional-label geometry. Warning shapes, attacks, health of
## confirmed focus, outlines and projectiles stay under the actual HUD/FX;
## no return value is a permission to hide any of these.
static func plan(rows: Array, bounds: Rect2, label_size: Vector2 = DEFAULT_LABEL, optional_budget: int = MAX_OPTIONAL, reserved: Array[Rect2] = []) -> Dictionary:
	var result := {"labels":[],"omittedIds":[],"confirmedWarnings":[],"packCounts":{},"eligible":0,"criticalOmitted":0,"keepTelegraphs":true,"keepProjectiles":true,"keepTargetOutline":true}
	if not bounds.has_area() or not bounds.position.is_finite() or not bounds.size.is_finite() or not label_size.is_finite() or label_size.x<=0 or label_size.y<=0:
		return result
	var eligible: Array[Dictionary] = []
	var seen := {}
	for row in rows:
		if not row is Dictionary or not row.get("id") is int or row.id<=0 or seen.has(row.id) or not row.get("info") is Dictionary or not _alive(row.info):
			continue
		seen[row.id]=true
		if row.get("warning") is Dictionary and not row.warning.is_empty():
			result.confirmedWarnings.append({"id":row.id,"warning":row.warning.duplicate(true)})
		if not row.get("position") is Vector2 or not row.position.is_finite() or not bounds.has_point(row.position):
			continue
		eligible.append(row)
		var pack: Variant=row.get("packId")
		if pack is String and not pack.is_empty():
			result.packCounts[pack]=int(result.packCounts.get(pack,0))+1
	eligible.sort_custom(func(a: Dictionary,b: Dictionary)->bool:
		var pa:=_priority(a)
		var pb:=_priority(b)
		if pa!=pb:return pa<pb
		var da: float=a.position.distance_squared_to(bounds.get_center())
		var db: float=b.position.distance_squared_to(bounds.get_center())
		return da<db if not is_equal_approx(da,db) else a.id<b.id)
	result.eligible=eligible.size()
	var occupied: Array[Rect2]=reserved.duplicate()
	var budget:=clampi(optional_budget,0,MAX_OPTIONAL)
	for row in eligible:
		var priority:=_priority(row)
		var info: Dictionary=row.info
		var placed:=false
		# Don't suppress confirmed target just to meet optional-label quota.
		if result.labels.size()<budget or priority==0:
			var size:=label_size.min(bounds.size)
			for offset in [0.0,-size.y-4.0,size.y+4.0]:
				var pos: Vector2=row.position-Vector2(size.x/2,size.y)+Vector2(0,offset)
				pos=pos.clamp(bounds.position,bounds.end-size)
				var rect:=Rect2(pos,size)
				var clipped:=false
				for existing in occupied:
					if rect.intersects(existing):
						clipped=true
						break
				if clipped and priority!=0:continue
				occupied.append(rect)
				result.labels.append({"id":row.id,"rect":rect,"selected":priority==0,"priority":priority,"name":str(info.get("name","")),"hp":info.hp,"maxHp":info.maxHp})
				placed=true
				break
		if not placed:
			result.omittedIds.append(row.id)
			if priority<=2:result.criticalOmitted+=1
	return result
