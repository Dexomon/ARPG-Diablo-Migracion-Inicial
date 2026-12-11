extends SceneTree
const Model = preload("res://scripts/regional_activity_view_v2/view_model.gd")
const Panel = preload("res://scripts/regional_activity_view_v2/regional_panel.gd")
const Catalog = preload("res://scripts/regional_activity_content/catalog.gd")
func _initialize()->void:
	var candidates := Catalog.list_for_zone("f1",42,15,0)
	if candidates.is_empty():
		quit(1)
		return
	var c: Dictionary=candidates[0]
	var snapshot := {"characterId":"fixture","activeCharacterId":"fixture","revision":1,"fixture":true,"rows":[{"candidate":c,"status":"offered","phaseId":c.primaryObjectiveId,"progress":0}]}
	var projected := Model.project(snapshot)
	if projected.is_empty() or projected.rows.size()!=1 or not projected.fixture or Model.legend().size()!=6:
		quit(1)
		return
	var invalid := snapshot.duplicate(true)
	invalid.rows[0].progress=1
	if not Model.project(invalid).is_empty():
		quit(1)
		return
	invalid=snapshot.duplicate(true)
	invalid.rows.append(invalid.rows[0])
	if not Model.project(invalid).is_empty():
		quit(1)
		return
	invalid=snapshot.duplicate(true)
	invalid.activeCharacterId="other"
	if not Model.project(invalid).is_empty():
		quit(1)
		return
	var legacy := {"capabilities":{"start":true,"claim":true}}
	var safe := Panel.read_only_legacy(legacy)
	if not legacy.capabilities.start or safe.capabilities.start or safe.capabilities.claim:
		quit(1)
		return
	var panel := Panel.new()
	root.add_child(panel)
	call_deferred("_check_panel",panel,snapshot)

func _check_panel(panel: Control,snapshot: Dictionary)->void:
	if not panel.refresh(snapshot):
		quit(1)
		return
	var stale := snapshot.duplicate(true)
	stale.revision=0
	if panel.refresh(stale):
		quit(1)
		return
	panel.free()
	print("055B regional read-only smoke OK")
	quit(0)
