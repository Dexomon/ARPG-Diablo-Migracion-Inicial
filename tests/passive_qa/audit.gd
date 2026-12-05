extends SceneTree

const Atlas := preload("../../scripts/passives/passive_atlas.gd")
const Audit := preload("../../scripts/passive_qa/effect_audit.gd")

func _initialize() -> void:
	var atlas := Atlas.pilot()
	var snap: Dictionary=atlas.snapshot()
	var failures := 0
	var invalid := 0
	var summary := Audit.audit_atlas(snap)
	if summary.status!="unmapped" or summary.nodes.size()!=127 or not summary.sources.is_empty(): failures+=1
	for node in snap.nodes:
		var report := Audit.audit_node(node)
		if report.status!="unmapped" or report.nodeId!=node.id or not report.sources.is_empty(): failures+=1
		for patch in [{"id":"extra"},{"kind":"falso"},{"region":true},{"cost":-1},{"stat":"health","value":800}]:
			var bad := Audit.audit_node(node.merged(patch,true))
			if bad.status!="invalid" or not bad.sources.is_empty(): failures+=1
			invalid+=1
	var restored: Dictionary=JSON.parse_string(JSON.stringify(snap))
	if Audit.audit_atlas(restored).status!="unmapped": failures+=1
	for k in ["nodes","edges","roots","regions"]:
		var bad := snap.duplicate(true)
		bad[k].clear()
		if Audit.audit_atlas(bad).status!="invalid": failures+=1
	summary.nodes.clear()
	if Audit.audit_atlas(snap).nodes.size()!=127: failures+=1
	print("nodos=",snap.nodes.size()," alteraciones=",invalid," fallos=",failures)
	quit(1 if failures else 0)
