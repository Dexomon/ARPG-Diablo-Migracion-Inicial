extends SceneTree
const Session = preload("res://scripts/integration/campaign/campaign_session.gd")
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
var failures := 0
var checks := 0

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func _initialize() -> void:
	var session = Session.new()
	check(session.configure("guide-test"),"configure")
	var rows := Catalog.all_objectives()
	for i in rows.size():
		var obj: Dictionary = rows[i]
		# Simulated objective projection only. No rewards or gameplay events.
		session._state.completed = []
		for j in i: session._state.completed.append(rows[j].id)
		session._state.revision = i
		var original: Dictionary = session.current()
		check(original == obj,"catalog order")
		original.title = "mutated"
		check(session.current() == obj,"defensive copy")
		var dest: String = session.destination_zone()
		check(not Catalog.World.get_zone(dest).is_empty(),"valid destination "+obj.id)
		var marker: String = session.refuge_marker()
		check(marker in ["","i0","i1","i2","i3","world"],"refuge marker")
		var before: Dictionary = session.export_checkpoint()
		for zone in Catalog.World.list_zones():
			check(not session.guidance(zone.id).is_empty(),"guidance "+obj.id+"/"+zone.id)
		check(session.export_checkpoint() == before,"read-only projection")
		check(session.hint() == session.hint(),"stable cached hint")
	session._state.completed = []
	for row in rows: session._state.completed.append(row.id)
	check(session.current().is_empty() and session.guidance("town").is_empty() and session.refuge_marker().is_empty(),"completion")
	print("CAMPAIGN_GUIDANCE: ",checks-failures,"/",checks)
	quit(0 if failures == 0 else 1)
