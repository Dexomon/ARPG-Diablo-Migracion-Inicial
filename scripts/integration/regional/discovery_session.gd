extends Node3D
## A's live interaction authority. One visit, one active event, no economic rewards.
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Events = preload("res://scripts/regional_event_core/event_catalog.gd")
const State = preload("res://scripts/regional_event_core/event_state.gd")
const Hud = preload("res://scripts/integration/regional/challenge_hud_a.gd")
const Challenge = preload("res://scripts/integration/regional/site_challenge_a.gd")
var challenges:=Challenge.new()
const Combat = preload("res://scripts/combat.gd")
const CONTACT := 1.6
const TARGET_RADIUS := 2.05
const PILOT := {"shrine":"relic","camp":"clear","enclave":"defend","watchtower":"roaming","shelter":"rescue","ruin":"survey","secret":"cipher","entrance":"route"}
const Citizen=preload("res://scripts/towns_c/citizen.gd")
const Roster=preload("res://scripts/towns_c/roster.gd")
var _journey
var _view
var _player
var _level: Callable
var _visit: String
var _clock := 0.0
var _refresh_at := 0
var _state: Dictionary = {}
var _proofs: Dictionary = {}
var _frozen_level := 1
var _targets: Dictionary = {}
var _hud
var _site_nodes: Dictionary = {}
var _marker_root: Node3D
var _terminal := false
var _combat_targets: Dictionary = {}
var _combat_labels: Dictionary = {}
var _rescued:Array[Node3D]=[]

func configure(journey, view, actor, level_provider: Callable, layout:Dictionary={}) -> void:
	_journey = journey
	_view = view
	_player = actor
	_level = level_provider
	_visit = "visit:%d" % journey.travel.snapshot().revision
	for placement in view.site_placements:
		var n := Node3D.new()
		n.position = view.position_for(placement)
		add_child(n)
		_site_nodes[placement.siteId] = n
	add_child(challenges)
	challenges.configure(self,layout)
	_hud = Hud.new()
	_hud.challenges=challenges
	add_child(_hud)
	_hud.configure(snapshot, action)
	_hud.panel.offset_left = -350
	_hud.panel.offset_right = -16
	_hud.panel.offset_top = 16
	_hud.panel.offset_bottom = 16

func _valid_contact(node: Node3D, radius: float = CONTACT) -> bool:
	return is_instance_valid(node) and is_instance_valid(_player) and _player.health.alive() and not _player.inventory_open and not get_tree().paused and _player.global_position.distance_to(node.global_position) <= radius and Combat.clear_path(_player,node)

func nearest_site() -> String:
	var best := ""
	var distance := CONTACT
	for id in _site_nodes:
		var n: Node3D = _site_nodes[id]
		var d: float = _player.global_position.distance_to(n.global_position)
		if d <= distance and _valid_contact(n):
			best = id
			distance = d
	return best

# Resolve E when independently placed merchants/chests overlap a POI.
# Terminal sites yield to loot. Explicit active objectives have priority at
# their own marker, not merely anywhere in the surrounding cell.
func interaction_distance()->float:
	if challenges.active():return challenges.distance()
	if not _state.is_empty() and _state.status=="active":
		for id in _targets:
			if _valid_contact(_targets[id],.85):return _player.global_position.distance_to(_targets[id].global_position)
	var id:=nearest_site()
	if id.is_empty() or _journey.site_result(id)!="":return INF
	# First E reveals the offer even when a merchant shares the same point.
	# Once the offer is open, the next E may reach the colocated chest/NPC.
	if not _state.is_empty() and _state.siteId==id:return INF
	return _player.global_position.distance_to(_site_nodes[id].global_position)

func nearby_hint() -> String:
	if challenges.active():return challenges.hint()
	if not _state.is_empty() and _state.status == "active":
		for id in _targets:
			if _valid_contact(_targets[id],.85):
				return "E · " + str(_targets[id].get_meta("caption"))
	var id := nearest_site()
	if id.is_empty(): return ""
	return "E · " + Sites.get_site(id).name

func interact() -> String:
	if get_tree().paused or not _player.health.alive() or _player.inventory_open: return ""
	if challenges.active():return challenges.interact()
	if not _state.is_empty() and _state.status == "active":
		for id in _targets:
			if _valid_contact(_targets[id],.85):
				var phase: Dictionary = Events.get_event(_state.eventId).phases[_state.phaseIndex]
				var selected: Array = []
				var phases: Array = Events.get_event(_state.eventId).phases
				var next_index: int = _state.phaseIndex+1
				if _state.progress+1 == phase.targetCount and next_index < phases.size() and phases[next_index].kind == "defeat":
					var needed: int = phases[next_index].targetCount
					selected = _eligible_enemies(_state.siteId,needed)
					if selected.size() < needed: return "Ya no quedan suficientes amenazas cercanas. Abandoná el encargo."
				if _emit(phase.kind,1,"target/"+id):
					if phase.kind=="rescue":_free_explorer(_targets[id])
					if not selected.is_empty(): _mark_combat_targets(selected)
					_sync_targets()
					if _state.status == "success": return "Encargo completado · registrado en esta sesión."
					return "Explorador liberado · reuní al grupo y avisá al puesto." if phase.kind=="rescue" else ("Exploración registrada · eliminá las amenazas señaladas." if not selected.is_empty() else "Objetivo registrado · seguí la siguiente señal.")
				return ""
	var id := nearest_site()
	if id.is_empty(): return ""
	_journey.discover_site(id)
	var site := Sites.get_site(id)
	if not PILOT.has(site.kind): return site.name + " · " + site.description
	if _journey.site_result(id) != "": return site.name + " · " + ("Completado" if _journey.site_result(id) == "success" else "Actividad finalizada")
	if not _state.is_empty() and _state.status == "active": return "Terminá o abandoná la investigación activa."
	if _state.is_empty() or _state.siteId != id:
		_clear_rescued()
		var spec_id := "event/%s/%s" % [site.tags[0],PILOT[site.kind]]
		_state = State.empty(spec_id,_visit,id)
		_proofs = {}
		_frozen_level = int(_level.call())
		_terminal = false
	if _state.status=="locked":challenges.preview(id)
	_hud.refresh()
	var needed := _combat_count()
	if not challenges.choices.is_empty():return site.name+" · Elegí un encargo o un desafío."
	if needed > 0 and _eligible_enemies(id,needed).size() < needed: return site.name + " · No hay suficientes amenazas vivas cercanas."
	return site.name + " · Aceptá el encargo en el panel."

func snapshot() -> Dictionary:
	if _state.is_empty() or not is_instance_valid(_player) or _player.inventory_open or get_tree().paused or not _player.health.alive(): return {}
	if _state.status != "active" and not _valid_contact(_site_nodes.get(_state.siteId)): return {}
	var s := {}
	for key in ["eventId","visitId","siteId","status","phaseIndex","progress","revision","deadlineMs"]:
		s[key] = _state[key]
	s["nowMs"] = int(_clock)
	s["canAccept"] = _state.status == "locked" and _valid_contact(_site_nodes.get(_state.siteId)) and int(_level.call()) >= int(Events.get_event(_state.eventId).minLevel) and _journey.site_result(_state.siteId) == ""
	if s.canAccept:
		var needed := _combat_count()
		if needed > 0: s["canAccept"] = _eligible_enemies(_state.siteId,needed).size() >= needed
	s["canAbandon"] = _state.status == "active"
	return s

func action(intent: Dictionary) -> bool:
	var s := snapshot()
	if s.is_empty() or intent.size() != 5: return false
	for k in ["eventId","visitId","siteId","revision"]:
		if intent.get(k) != s[k]: return false
	var kind = intent.get("kind")
	if kind == "accept" and s.canAccept:
		_frozen_level = int(_level.call())
		if not _emit("accept",0,"accept"): return false
		_sync_targets()
		return true
	if kind == "abandon" and s.canAbandon:
		if not _emit("abandon",0,"abandon"): return false
		_sync_targets()
		return true
	return false

func _emit(kind: String, count: int, occurrence: String) -> bool:
	if _state.is_empty(): return false
	var spec := Events.get_event(_state.eventId)
	var id := "receipt:%d" % (_state.revision+1)
	var event := {"id":id,"kind":kind,"phaseId":spec.phases[_state.phaseIndex].id,"targetId":_state.siteId,"count":count,"nowMs":int(_clock)}
	var candidate := _proofs.duplicate(true)
	candidate[id] = {"event":event,"eventId":_state.eventId,"visitId":_visit,"siteId":_state.siteId,"occurrenceId":occurrence}
	var authority := {"eventId":_state.eventId,"visitId":_visit,"siteId":_state.siteId,"level":_frozen_level,"nowMs":int(_clock),"occurrences":candidate}
	var next := State.apply(_state,event,authority)
	if next.is_empty(): return false
	_state = next
	_proofs = candidate
	if _state.status in ["success","failure"] and not _terminal:
		_terminal = true
		_journey.finish_site(_state.siteId,_state.status)
	return true

func _sync_targets() -> void:
	if is_instance_valid(_marker_root):
		remove_child(_marker_root)
		_marker_root.queue_free()
	_marker_root = null
	_targets.clear()
	if _state.status != "active":
		_clear_combat_targets()
		return
	var phase: Dictionary = Events.get_event(_state.eventId).phases[_state.phaseIndex]
	if phase.kind == "defeat": return
	_marker_root = Node3D.new()
	add_child(_marker_root)
	var center: Vector3 = _site_nodes[_state.siteId].position
	for i in range(_state.progress,phase.targetCount):
		var index: int = _state.phaseIndex*3+i
		var angle := TAU*float(index)/7.0
		var marker := Node3D.new()
		marker.position = center + Vector3(cos(angle)*TARGET_RADIUS,0,sin(angle)*TARGET_RADIUS)
		# The reserved site cell must contain the contact; avoid a marker beyond
		# the collision wall on compact layouts.
		var center_cell:Vector2i=_view.cell_at(to_global(center))
		if _view.cell_at(to_global(marker.position))!=center_cell:
			marker.position=center+Vector3(cos(angle),0,sin(angle))*minf(1.2,_view.tile_size*.28)
		_marker_root.add_child(marker)
		var label := Label3D.new()
		label.position.y = .9
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 28
		label.pixel_size = .007
		label.outline_size = 6
		var caption := "Señal %d" % (i+1)
		if _state.eventId.ends_with("/relic"): caption = "Sellar pedestal" if phase.kind == "interact" else "Inscripción %d" % (i+1)
		elif _state.eventId.ends_with("/rescue"):
			caption="Liberar explorador %d"%(i+1) if phase.kind=="rescue" else ("Avisar al campamento" if phase.kind=="interact" else "Localizar exploradores")
		elif _state.eventId.ends_with("/survey"):caption="Registrar plano de la ruina" if phase.kind=="interact" else "Examinar vestigio %d"%(i+1)
		elif _state.eventId.ends_with("/cipher"):caption="Resolver inscripción" if phase.kind=="interact" else "Leer indicio %d"%(i+1)
		elif _state.eventId.ends_with("/route"):caption="Colocar señal de orientación" if phase.kind=="interact" else "Revisar paso %d"%(i+1)
		elif phase.kind == "interact": caption = "Informar" if _state.phaseIndex>0 else "Activar señal"
		else: caption = "Reconocer pista %d" % (i+1)
		label.text = "E · "+caption
		label.modulate = Color("#f0ce88")
		marker.add_child(label)
		var mesh := CylinderMesh.new()
		mesh.top_radius = .22
		mesh.bottom_radius = .34
		mesh.height = .46
		mesh.radial_segments = 7
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#9ba39d")
		mat.emission_enabled = true
		mat.emission = Color("#b49354")
		mat.emission_energy_multiplier = .45
		mesh.material = mat
		var art := MeshInstance3D.new()
		art.mesh = mesh
		art.position.y = .23
		if phase.kind=="rescue":
			art.free()
			var citizen:=Citizen.new()
			marker.add_child(citizen)
			var rng:=RandomNumberGenerator.new()
			rng.seed=(_journey.seed+i+_state.phaseIndex*101)&0xffffffff
			citizen.dress(Roster.resident(rng),"traveler")
		else:marker.add_child(art)
		marker.set_meta("caption",caption)
		_targets["%d/%d" % [_state.phaseIndex,i]] = marker

func _free_explorer(marker:Node3D)->void:
	for child in marker.get_children():
		if not child is Citizen:continue
		var person:Citizen=child
		person.reparent(self,true)
		_rescued.append(person)
		var center:Vector3=_site_nodes[_state.siteId].global_position
		var spot:=center+Vector3(-.75+float(_rescued.size()-1)*.75,0,-.7)
		person.walking=1.0
		var tween:=person.create_tween()
		tween.tween_property(person,"global_position",spot,.65)
		tween.tween_callback(person.set.bind("walking",0.0))
		break

func _clear_rescued()->void:
	for person in _rescued:
		if is_instance_valid(person):person.queue_free()
	_rescued.clear()

func suspend_view()->void:
	if is_instance_valid(_hud):_hud.panel.hide()

func advance(delta: float) -> void:
	if get_tree().paused or _player.inventory_open: 
		_hud.panel.hide()
		return
	challenges.advance(delta)
	_clock += maxf(0,delta)*1000.0
	if not _state.is_empty() and _state.status == "active":
		if not _player.health.alive():
			cancel()
		elif int(_clock) >= _state.deadlineMs:
			if _emit("timeout",0,"timeout"): _sync_targets()
	if int(_clock) >= _refresh_at:
		_refresh_at = int(_clock)+150
		_hud.refresh()

func cancel() -> void:
	challenges.cancel("travel")
	if not _state.is_empty() and _state.status == "active":
		if _emit("abandon",0,"abandon"): _sync_targets()

func hud_visible() -> bool:
	return is_instance_valid(_hud) and _hud.panel.visible


## Real encounter members only. Path distance from the camp bounds the objective.
func _combat_count() -> int:
	for phase in Events.get_event(_state.eventId).phases:
		if phase.kind == "defeat": return phase.targetCount
	return 0

func _eligible_enemies(site_id: String, count: int = 8) -> Array:
	if not _site_nodes.has(site_id): return []
	var site: Node3D = _site_nodes[site_id]
	var cell: Vector2i = _view.cell_at(site.global_position)
	var candidates: Array = []
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.get_parent()!=_view or enemy.boss or not enemy.health.alive(): continue
		var id: String = enemy.get_meta("region_spawn_id","")
		if id.is_empty() or _journey.defeated(id): continue
		var distance: int = _view.distance_tiles(_view.cell_at(enemy.global_position),cell)
		if distance < 0 or distance > 12: continue
		candidates.append({"id":id,"node":enemy,"distance":distance})
	candidates.sort_custom(func(a,b): return a.distance < b.distance if a.distance != b.distance else a.id < b.id)
	return candidates.slice(0,count)

func _mark_combat_targets(candidates: Array) -> void:
	_clear_combat_targets()
	for candidate in candidates:
		var node: Node3D = candidate.node
		_combat_targets[candidate.id] = node
		var label := Label3D.new()
		label.text = "◆ Encargo"
		label.position.y = 2.6
		label.font_size = 26
		label.pixel_size = .007
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("#f0ce88")
		node.add_child(label)
		_combat_labels[candidate.id] = label

func _clear_combat_targets() -> void:
	for label in _combat_labels.values():
		if is_instance_valid(label): label.queue_free()
	_combat_labels.clear()
	_combat_targets.clear()

## Called only after arena validates and records the actual defeated actor.
func record_defeat(enemy: Node3D) -> bool:
	if challenges.active():return challenges.defeat(enemy)
	if _state.is_empty() or _state.status != "active" or Events.get_event(_state.eventId).phases[_state.phaseIndex].kind != "defeat": return false
	if not is_instance_valid(enemy) or enemy.get_parent()!=_view or enemy.health.alive() or get_tree().paused: return false
	var id: String = enemy.get_meta("region_spawn_id","")
	if not _combat_targets.has(id) or _combat_targets[id] != enemy or not _journey.defeated(id): return false
	var previous_phase: int = _state.phaseIndex
	if not _emit("defeat",1,"defeat/"+id): return false
	if is_instance_valid(_combat_labels.get(id)): _combat_labels[id].queue_free()
	_combat_labels.erase(id)
	_combat_targets.erase(id)
	if _state.status=="success" or _state.phaseIndex != previous_phase: _sync_targets()
	return true
