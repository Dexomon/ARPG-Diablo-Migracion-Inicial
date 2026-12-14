extends RefCounted
const Audit=preload("res://scripts/presentation_v2/v2_runtime_parity_audit/audit.gd")
const Progress=preload("res://scripts/presentation_v2/v2_rift_progress_view/progress.gd")
## Use exact imported 105D projection; do not recalculate a clock.
static func inspect(s:Dictionary,confirmed:bool,stone_before:Variant=null,stone_after:Variant=null)->Dictionary:
	if not confirmed or not Audit.inspect("rift",s).compatible:return {}
	var p:=Progress.project(s,true)
	if p.is_empty() or not s.remaining is int or s.remaining<0 or not s.exitUnlocked is bool:return {}
	if s.exitUnlocked!=(s.state=="won"):return {}
	if s.state=="failed" and s.remaining!=0:return {}
	if not s.registered is Array or s.registered.size()>512:return {}
	var extreme:bool=s.context.activityType=="extreme_rift"
	var stone_known:bool=stone_before is int and stone_after is int
	var stone_ok:bool=stone_known and stone_before>=0 and stone_after>=0 and stone_before-stone_after==(1 if extreme else 0)
	return {"display":p,"timerHidden":p.timerMs==null,"matchesMode":(p.timerMs!=null)==extreme,"exitUnlocked":s.exitUnlocked,"remaining":s.remaining,"stoneKnown":stone_known,"stoneMatchesEntry":stone_ok if stone_known else null,"terminal":s.state!="active","rewardEnabled":false}
