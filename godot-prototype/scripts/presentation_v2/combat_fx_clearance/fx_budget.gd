extends RefCounted
## Read-only budget for optional extra decoration. Existing C stage, enemy
## telegraphs, projectile anchors, hit resolution and event counts untouched.
const BASE_EXTRA:=96
const RESERVE_FRACTION:=0.25
static func batch(stage:MultiMeshInstance3D,limit:int)->Dictionary:
	if not is_instance_valid(stage) or limit<=0:return {"available":false}
	var used:Variant=stage.get("used")
	if not used is int or used<0 or used>limit:return {"available":false,"reason":"invalid batch count"}
	var visible_count:=0
	if stage.multimesh!=null:
		visible_count=stage.multimesh.visible_instance_count
		if visible_count<0:visible_count=stage.multimesh.instance_count
	return {"available":true,"used":used,"limit":limit,"visibleCount":visible_count,"inSync":used==visible_count,"saturated":used>=limit,"headroom":limit-used}
static func select(skill:Dictionary,enemy:Dictionary,optional_requested:int,labels:Dictionary={}) -> Dictionary:
	var result:={"extraDecoration":0,"quality":"unavailable","keepProjectiles":true,"keepTelegraphs":true,"keepHitConfirmation":true,"keepTarget":true,"visualOcclusionMeasured":false}
	for sample in [skill,enemy]:
		if not sample.get("available",false) or not sample.get("inSync",false) or not sample.get("used") is int or not sample.get("limit") is int or not sample.get("headroom") is int or sample.limit<=0 or sample.used<0 or sample.used>sample.limit:return result
	var a:float=float(skill.used)/float(skill.limit)
	var b:float=float(enemy.used)/float(enemy.limit)
	var pressure:=maxf(a,b)
	var reserve_a:=maxi(0, floori(skill.limit*(1-RESERVE_FRACTION))-skill.used)
	var reserve_b:=maxi(0, floori(enemy.limit*(1-RESERVE_FRACTION))-enemy.used)
	var congested:bool=labels.get("criticalOmitted",0)>0 or labels.get("omittedIds",[]).size()>8
	var budget:=mini(BASE_EXTRA,mini(reserve_a,reserve_b))
	if congested:budget=mini(24,budget)
	result.quality="minimal" if pressure>=.75 or congested else "normal"
	result.extraDecoration=clampi(optional_requested,0,budget)
	result.pressure=pressure
	result.skillHeadroom=skill.headroom
	result.enemyHeadroom=enemy.headroom
	return result

static func stage_records(stage:MultiMeshInstance3D)->Dictionary:
	if not is_instance_valid(stage):return {}
	var counts:={}
	for name in ["_moving","_lasting","_pulses","_sparks","_auras","_status","_swings"]:
		var value:Variant=stage.get(name)
		if value is Array or value is Dictionary:counts[name.trim_prefix("_")]=value.size()
	return counts
