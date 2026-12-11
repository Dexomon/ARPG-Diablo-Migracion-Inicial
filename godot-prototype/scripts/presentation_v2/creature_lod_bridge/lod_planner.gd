extends RefCounted
## Pure visual budget, no actor activation or gameplay changes.
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const CAP=256
const PROFILES={"low":{"near":8.0,"far":12.0,"full":12,"animate":24,"swaps":4},"standard":{"near":12.0,"far":17.0,"full":32,"animate":64,"swaps":8},"high":{"near":16.0,"far":22.0,"full":64,"animate":128,"swaps":12}}
const STATES=["idle","walk","attack","anticipate","defeat"]
var _registry:=Registry.new()
var _previous:Dictionary={}
var _identity:Dictionary={}
func plan(rows:Array,profile:String="standard")->Dictionary:
	if not PROFILES.has(profile) or rows.size()>CAP: return {}
	var cfg:Dictionary=PROFILES[profile]
	var work:Array[Dictionary]=[]
	var ids:Dictionary={}
	for raw in rows:
		if not raw is Dictionary: return {}
		var id:Variant=raw.get("id")
		var creature:Variant=raw.get("creatureId")
		var distance:Variant=raw.get("distance")
		var state:Variant=raw.get("semantic")
		var focus:Variant=raw.get("focused",false)
		if not id is String or id.is_empty() or id.length()>128 or ids.has(id) or not creature is String or not state is String or state not in STATES or not focus is bool: return {}
		if not (distance is int or distance is float) or not is_finite(float(distance)) or distance<0: return {}
		if _identity.has(id) and _identity[id]!=creature: return {}
		var full:=_registry.lookup(creature,0)
		var low:=_registry.lookup(creature,1)
		if full.is_empty() or low.is_empty(): return {}
		ids[id]=creature
		var old:Dictionary=_previous.get(id,{})
		var action:bool=state in ["attack","anticipate","defeat"]
		var priority:int=(4 if full.boss else 0)+(2 if focus else 0)+(1 if action else 0)
		var wanted:bool=full.boss or focus or float(distance)<=(float(cfg.far) if old.get("lod",1)==0 else float(cfg.near))
		work.append({"id":id,"creatureId":creature,"distance":float(distance),"semantic":state,"focused":focus,"priority":priority,"wanted":wanted,"old":old,"full":full,"low":low,"action":action,"lod":int(old.get("lod",1))})
	work.sort_custom(func(a,b): return a.priority>b.priority if a.priority!=b.priority else (a.distance<b.distance if a.distance!=b.distance else a.id<b.id))
	var targets:Dictionary={}
	var target_count:=0
	for row in work:
		# Some base models only have one detail level. Keep their correct identity.
		var target:=1
		if row.low.actualLod==0: target=0
		elif row.wanted and target_count<int(cfg.full):
			target=0
			target_count+=1
		targets[row.id]=target
	var swaps:=0
	var count:=0
	for row in work:
		if row.low.actualLod==0:
			row.lod=0
		elif row.lod==0: count+=1
	# Demote first, farthest/lowest priority first. Don't interrupt active animation.
	for i in range(work.size()-1,-1,-1):
		var row:Dictionary=work[i]
		if row.low.actualLod==0 or row.lod!=0 or targets[row.id]!=1 or row.action: continue
		if swaps>=int(cfg.swaps): break
		row.lod=1
		count-=1
		swaps+=1
	for row in work:
		if row.low.actualLod==0 or row.lod!=1 or targets[row.id]!=0 or (row.action and not row.old.is_empty()): continue
		if swaps>=int(cfg.swaps) or count>=int(cfg.full): break
		row.lod=0
		count+=1
		swaps+=1
	var next:Dictionary={}
	var animation_count:=0
	var required:=0
	var triangles:=0
	var forced_full:=0
	var output:Array[Dictionary]=[]
	for row in work:
		var record:Dictionary=row.full if row.lod==0 else row.low
		var must:bool=row.action or row.focused or record.boss
		var animate:=must or animation_count<int(cfg.animate)
		if must: required+=1
		if animate: animation_count+=1
		if row.low.actualLod==0: forced_full+=1
		triangles+=int(record.get("triangles",0))
		next[row.id]={"lod":row.lod}
		output.append({"id":row.id,"creatureId":row.creatureId,"lod":row.lod,"actualLod":record.actualLod,"modelKey":record.modelKey,"semantic":row.semantic,"animateLocomotion":animate,"requiredAnimation":must,"triangleEstimate":int(record.get("triangles",0))})
	_previous=next
	_identity=ids
	return {"entries":output,"swaps":swaps,"fullSelectable":count,"fullCap":cfg.full,"forcedFull":forced_full,"animationCount":animation_count,"requiredAnimation":required,"animationSoftCap":cfg.animate,"triangleEstimate":triangles,"overFullCap":maxi(0,count-int(cfg.full)),"overAnimationCap":maxi(0,animation_count-int(cfg.animate))}
func clear()->void:
	_previous.clear()
	_identity.clear()
