extends RefCounted
const Data = preload("review_data.gd")
const Acceptance = preload("res://scripts/world_v2/act_integration_acceptance/acceptance.gd")
static func review()->Dictionary:
	var rows: Array[Dictionary]=[]
	for priority in [0,1]:
		for g in Data.DATA.gaps:
			if g.priority==priority:
				var row: Dictionary=g.duplicate(true)
				row["runtimeCertified"]=false
				rows.append(row)
	return {"sourceB":Data.DATA.sourceB,"targetA":Data.DATA.targetA,"entries":Data.DATA.entries.duplicate(true),"gaps":rows,"conditionalBlocked":Data.DATA.conditionalBlocked.duplicate(),"acceptance":Acceptance.checklist(),"activationAllowed":false}
static func validate_manifest()->bool:
	var parent: String=Data.DATA.baseB
	var ids: Dictionary={}
	for row in Data.DATA.entries:
		if row.base!=parent or ids.has(row.block) or row.merged or row.state!="open":
			return false
		parent=row.head
		ids[row.block]=true
	if parent!=Data.DATA.sourceB or ids.has(65):
		return false
	for gap in Data.DATA.gaps:
		for b in gap.bBlocks:
			if not ids.has(b):
				return false
	return true
