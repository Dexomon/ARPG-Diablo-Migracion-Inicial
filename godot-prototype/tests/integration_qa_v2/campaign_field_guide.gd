extends SceneTree
const Guide = preload("res://scripts/integration_c/campaign_field_guide.gd")
const PanelGuide = preload("res://scripts/integration_c/campaign_guide_panel.gd")
var failures := 0
var checks := 0
var calls := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func provide() -> Dictionary:
	push_error("Guide must not request a new quest snapshot")
	failures += 1
	return {}

func region_population_snapshot() -> Dictionary:
	calls += 1
	return {"zoneId":"m0"}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var zones := Guide.World.list_zones()
	for a in zones:
		for b in zones:
			var route := Guide.route(a.id,b.id)
			check(not route.is_empty() and route.front()==a.id and route.back()==b.id and route.size()<=7,"endpoints")
			for i in range(1,route.size()):
				check(not Guide.World.get_gate(route[i-1],route[i]).is_empty(),"gate")
	check(Guide.route("m0","l0")==["m0","c0","f0","l0"],"mine to lair")
	check(Guide.route("","l0").is_empty(),"invalid origin")
	var count := 0
	for obj in Guide.Campaign.all_objectives():
		var copy := obj.duplicate(true)
		check(not Guide.order(obj,0).is_empty(),"instructions "+obj.id)
		var list := Guide.destinations(obj)
		check(not list.is_empty(),"zone "+obj.id)
		for zone in list:
			check(not Guide.World.get_zone(zone).is_empty(),"catalog")
			var enemies := Guide.candidates(zone,obj)
			if obj.kind=="defeat": check(not enemies.is_empty(),"defeat roster")
			for enemy in enemies:
				var guardian: bool = obj.targetId in Guide.Campaign.BOSSES
				var line := Guide.counter(enemy,guardian)
				check("Aviso" in line and "Recuperación" in line,"combat hints")
				if guardian: check(enemy.id==obj.targetId and "escudo" in line,"guardian")
				if obj.id=="camp-0-elites": check(enemy.get("source","")=="campaign-context-1" and enemy.has("creatureId"),"campaign watch")
		var panel := PanelGuide.new()
		root.add_child(panel)
		panel.setup(obj,provide)
		check(calls==count and not panel._details.visible,"lazy")
		panel._toggle.button_pressed = true
		count += 1
		check(calls==count and panel._origin=="m0","read once")
		check(panel._details.visible and not panel._route.text.is_empty(),"route shown")
		if obj.id=="camp-0-elites":
			check(panel._destinations[panel._areas.selected]=="m0","local suggestion")
		for i in list.size():
			panel._select_area(i)
			for j in panel._entries.size():
				panel._select_enemy(j)
				check(not panel._advice.text.is_empty(),"enemy picker")
		check(obj==copy,"immutable")
		panel.free()
	check(count==41,"41 objectives")
	print("Campaign field guide ",checks," checks, ",failures," failures")
	quit(int(failures>0))
