extends RefCounted
## A's experimental additive 021C effect rules; no topology or save changes.
const Design=preload("res://scripts/passive_design_core/passive_design.gd")
const STATS=["str","dex","int","vit","armor","resistance","additive","healthPct","skillDamage","critChance","critExtra","attacksPerSecond","resourceGeneration","resourceCost","cooldown","block","dodge","reduction"]
static var _rules: Dictionary={}
static func _rule(id: String) -> Dictionary:
	if _rules.is_empty():
		for row in Design.list_proposals(): _rules[row.id]=row
	return _rules.get(id,{})
static func _source(id: String,row: Dictionary,choice: String="") -> Dictionary:
	var stat: String=row.get("stat","")
	var value: Variant=row.get("value")
	if stat not in STATS or row.get("operator")!="add" or not (value is int or value is float) or not is_finite(value) or value<=0: return {}
	return {"id":"atlas/"+id+"/"+stat,"category":"atlas","source":id,"stat":stat,"value":float(value),"choice":choice}
static func describe(id: String,profile: Dictionary) -> Dictionary:
	var rule:=_rule(id)
	if rule.is_empty(): return {"nodeId":id,"status":"root_or_unknown","allocated":false,"sources":[],"potential":[]}
	var owned: bool=id in profile.get("allocated",[])
	var potential: Array[Dictionary]=[]
	var chosen:=""
	var selected: Dictionary={}
	if rule.kind=="engarce":
		return {"nodeId":id,"status":"jewel_pending","allocated":owned,"sources":[],"potential":[]}
	if rule.kind=="maestría":
		for option in rule.options:
			var candidate:=_source(id,rule.options[option],option)
			if not candidate.is_empty(): potential.append(candidate)
		for pair in profile.get("masteries",[]):
			if pair[0]==id: chosen=pair[1]
		if owned and chosen in rule.options: selected=_source(id,rule.options[chosen],chosen)
	else:
		selected=_source(id,rule)
		if not selected.is_empty(): potential.append(selected)
	var active: Array[Dictionary]=[]
	if owned and not selected.is_empty(): active.append(selected)
	return {"nodeId":id,"allocated":owned,"status":"active" if not active.is_empty() else ("choose_mastery" if owned and rule.kind=="maestría" else "available"),"sources":active,"potential":potential,"choice":chosen}
# Only PassiveAuthority calls with its validated state; never from UI input.
static func contributions(profile: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for id in profile.get("allocated",[]):
		out.append_array(describe(id,profile).sources)
	return out
static func valid_source(source: Variant) -> bool:
	if not source is Dictionary or not source.get("source") is String or not source.get("choice") is String: return false
	var rule:=_rule(source.source)
	if rule.is_empty() or rule.kind=="engarce": return false
	var expected: Dictionary={}
	if rule.kind=="maestría":
		if source.choice not in rule.options: return false
		expected=_source(source.source,rule.options[source.choice],source.choice)
	elif source.choice.is_empty(): expected=_source(source.source,rule)
	return not expected.is_empty() and source==expected
