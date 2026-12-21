extends SceneTree
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const View = preload("res://scripts/world/region_view.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	verify(scene.calibrated and scene.in_refuge and scene.region_panel != null,"actual refuge with world map")
	var player = scene.player
	var probe = Bridge.new()
	verify(probe.configure("test-world",713,0),"isolated travel authority")
	var prepared: Dictionary = probe.prepare("f0",1,scene.battle)
	verify(not prepared.is_empty(),"Act I event population prepares successfully")
	if prepared.is_empty():quit(1);return
	var forged := prepared.duplicate(true)
	forged.arrival.x += 1
	verify(not probe.commit(forged,1,scene.battle) and probe.zone() == "town","mutated arrival rejected atomically")
	verify(probe.commit(prepared,1,scene.battle) and not probe.commit(prepared,1,scene.battle),"travel receipt cannot replay")
	for index in range(5):
		var meta := Bridge.Catalog.get_region("f%d" % index)
		verify(Bridge.eligible(meta.zoneId,meta.minLevel) and not Bridge.eligible(meta.zoneId,meta.minLevel-1),"technical act threshold %d" % (index+1))
	var inv = scene.inventory
	var workshop = scene.workshop
	verify(not scene._start_region("f0",713),"remote entry rejected")
	scene._toggle_menu(scene.region_panel)
	scene.region_panel._cards[0].pressed.emit()
	scene.region_panel._cards[0].pressed.emit()
	verify(scene.in_refuge and paused,"map inspection cannot teleport")
	scene._close_panels()
	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	verify(scene._interact() and paused and scene.region_panel.panel.visible and scene.region_panel._can_enter,"physical refuge world gate opens paused map")
	scene.region_panel._cards[1].pressed.emit()
	verify(scene.in_refuge and scene.region_panel._message.text.contains("bloqueado"),"Act II blocked by level")
	scene.region_panel._cards[0].pressed.emit()
	verify(scene.in_refuge,"first click confirms entry")
	scene.region_panel._cards[0].pressed.emit()
	await physics_frame
	verify(not scene.in_refuge and not paused and scene.region_journey != null and scene.region_layout.zoneId == "f0","Act I physical entry starts region")
	if scene.region_journey == null: quit(1); return
	var journey = scene.region_journey
	var layout: Dictionary = scene.region_layout.duplicate(true)
	var gate: Dictionary = layout.gates.filter(func(g):return g.toZone=="town")[0]
	verify(scene.region_view.cell_at(player.global_position) == Vector2i(gate.x,gate.y),"arrival is reciprocal town gate")
	verify(scene.region_map.visible and not scene.refuge_map.visible and scene.remaining == Bridge.Population.compose(layout).size(),"logical population and minimap")
	var active: Array = get_nodes_in_group("enemies").filter(func(n): return n.get_parent()==scene._zone and n.health.alive())
	verify(active.size()+scene._region_spawn_pending.size()==scene.remaining and not scene._region_spawn_pending.is_empty(),"active and pending population conserved")
	var population: Dictionary = scene.region_population_snapshot()
	verify(population.balanced and population.liveNodes==active.size() and population.dormant>0,"regional dormant nodes keep identity and logical population")
	verify(population.lastBatch<=scene.REGION_SPAWN_BATCH and population.lastTickUsec>=0,"bounded batch and measured CPU tick")
	var prepared_live:Dictionary=journey._prepared["f0"]
	var coherent:=true
	for member in prepared_live.members:
		if member.id==member.baseId:continue
		var anchor:Dictionary=prepared_live.creatures[member.baseId]
		var companion:Dictionary=prepared_live.creatures[member.id]
		if not anchor.has("spawnId") or not companion.has("spawnId"):coherent=false;break
		# Campaign elite overrides a canonical anchor after preparation.
		if member.baseId in prepared_live.members.filter(func(m):return m.has("campaignEliteId")).map(func(m):return m.id):continue
		if Bridge.faction(anchor.creatureId)!=Bridge.faction(companion.creatureId):coherent=false;break
	verify(coherent,"companions share coherent regional faction")
	var initial: Dictionary = journey.exploration()
	verify(initial.size() > 0 and initial.size() < layout.width*layout.height and initial.has(Vector2i(gate.x,gate.y)),"arrival reveals local terrain only")
	verify(scene.region_view.tile_size == 9.0 and scene.region_view.dimensions_m() == Vector2(layout.width,layout.height)*9.0,"field physical size tripled")
	verify(scene.region_view.decoration.inspection().paletteId == layout.paletteId and scene.region_view.scenery_count > 0 and scene.region_view.border_count > 0,"biome presentation and batched scenery")
	verify(scene.region_map._known_floors > 0 and scene.region_map.percent() < 100,"local map shows actual exploration")
	scene._toggle_menu(scene.local_region_panel)
	verify(paused and scene.local_region_panel.panel.visible and scene.local_region_panel._map.overview,"local map pauses with full regional overview")
	scene.local_region_panel.close_button.pressed.emit()
	await process_frame
	verify(not paused and not player.inventory_open,"local map close resumes")
	var bad: Vector2i = Vector2i(-1,-1)
	verify(not journey.reveal(bad) and journey.exploration() == initial,"invalid reveal rejected")
	verify(scene.region_view.wall_bodies > 0 and scene.region_view.distance_tiles(Vector2i(gate.x,gate.y),Vector2i(layout.entrance.x,layout.entrance.y)) >= 0,"geometry/collision and shared pathfinding")
	verify(not scene.switch_character("cazador") and not scene.start_dungeon("crypt") and not scene._go_refuge(),"no teleport into other activities")
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var enemy = get_nodes_in_group("enemies").filter(func(n): return str(n.get_meta("region_spawn_id","")).contains("/wing/"))[0]
	var defeated_id: String = enemy.get_meta("region_spawn_id")
	enemy.receive_hit(enemy.health.current)
	var xp: float = player.progression.snapshot().totalXp
	var gold: int = workshop.wallet_gold()
	var remaining: int = scene.remaining
	scene._on_enemy_defeated(enemy)
	verify(journey.defeated(defeated_id) and scene.remaining == remaining and player.progression.snapshot().totalXp == xp and workshop.wallet_gold() == gold,"duplicate defeat cannot grant rewards")
	verify(not scene._travel_region("c0"),"no remote region jump")
	var forward: Dictionary = layout.gates.filter(func(g):return g.toZone=="c0")[0]
	player.global_position = scene.region_view.position_for(forward)
	await physics_frame
	player.health.current = maxi(1,player.health.maximum/2)
	player.potion_cooldown = 19.0
	var hp: int = player.health.current
	if not scene._travel_region("c0"):
		verify(scene._pending_region_gate == "c0","uncollected loot requires confirmation")
		verify(scene._travel_region("c0"),"confirmed physical passage")
	verify(scene.region_layout.zoneId == "c0" and scene.region_journey == journey,"same expedition in cave")
	verify(scene.region_view.tile_size == 6.0,"secondary region doubled")
	verify(not journey.record_defeat(defeated_id),"foreign region member rejected")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var back: Dictionary = scene.region_layout.gates.filter(func(g):return g.toZone=="f0")[0]
	verify(scene.region_view.cell_at(player.global_position) == Vector2i(back.x,back.y),"reciprocal cave gate arrival")
	verify(player.health.current == hp and is_equal_approx(player.potion_cooldown,19.0),"travel does not refill health or reset potion cooldown")
	verify(scene._travel_region("f0"),"travel back")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	verify(scene.region_layout == layout and scene.remaining == remaining and not get_nodes_in_group("enemies").any(func(n):return n.get_meta("region_spawn_id","")==defeated_id),"return uses identical layout and defeated actor stays absent")
	if not scene._region_spawn_pending.is_empty():
		var waiting: Dictionary = scene._region_spawn_pending[0]
		var before_pending: int = scene._region_spawn_pending.size()
		var saved_pos: Vector3 = player.global_position
		player.global_position=waiting.pos
		scene._tick_region_population(0.0,true)
		verify(scene._region_spawn_pending.size()<before_pending and scene.remaining==remaining,"proximity activation transfers population without adding rewards or members")
		var live_ids := {}
		for mob in get_nodes_in_group("enemies"):
			if mob.get_parent()!=scene._zone or not mob.health.alive(): continue
			live_ids[mob.get_meta("region_spawn_id","")]=true
			mob.set_physics_process(false)
		verify(live_ids.size()+scene._region_spawn_pending.size()==scene.remaining and not live_ids.has(defeated_id),"no duplicate or resurrected regional members")
		player.global_position=saved_pos
	else: verify(false,"expected pending distant packs")
	verify(initial.keys().all(func(c): return journey.exploration().has(c)),"exploration retained on return")
	# Live reserved sites, not a synthetic effect callback.
	var blessings:Dictionary=scene.blessings.inspection()
	verify(blessings.size()==2,"healing and power POIs prepared")
	var original_pos:Vector3=player.global_position
	var original_hp:int=player.health.current
	for site_id in blessings:
		var row:Dictionary=blessings[site_id]
		player.global_position=row.position+Vector3(.35,.1,0)
		if row.kind=="healing":
			player.health.current=maxi(1,player.health.maximum-10)
			scene.blessings.advance(.2)
			verify(player.health.current==player.health.maximum and journey.blessing_claimed(site_id) and journey.site_result(site_id)=="","healing fountain restores life without consuming regional event")
			player.health.current=maxi(1,player.health.maximum-10)
			scene.blessings.advance(.2)
			verify(player.health.current<player.health.maximum,"used fountain cannot heal twice")
		else:
			player.skill_runtime.buff_time=0.0
			scene.blessings.advance(.2)
			verify(player.skill_runtime.buff_time==30.0 and is_equal_approx(player.skill_runtime.damage_multiplier(),1.4) and is_equal_approx(player.skill_runtime.attack_speed_multiplier(),1.3),"power crystal applies existing timed buff")
			player.skill_runtime.buff_time=0.0
			scene.blessings.advance(.2)
			verify(player.skill_runtime.buff_time==0.0,"used crystal cannot refresh")
	player.health.current=original_hp
	player.global_position=original_pos
	# Actual world treasure nodes and canonical inventory receipt.
	var buried
	var guarded
	var merchant
	for treasure in scene.regional_treasures.values():
		if treasure.spec.kind=="buried":buried=treasure
		elif treasure.spec.kind=="guarded_chest" and guarded==null:guarded=treasure
		elif treasure.spec.kind=="wandering_merchant":merchant=treasure
	verify(is_instance_valid(buried),"buried treasure at reserved ruin")
	verify(is_instance_valid(guarded) and not guarded.available(),"guarded chest initially locked")
	if is_instance_valid(buried):
		var before_bag:int=inv.bag_count()
		var before_gold:int=workshop.wallet_gold()
		var treasure_pos:Vector3=buried.global_position
		verify(not buried.interact(inv,treasure_pos+Vector3(10,0,0)),"remote treasure rejected")
		verify(buried.interact(inv,treasure_pos) and inv.bag_count()==before_bag+1 and workshop.wallet_gold()>before_gold,"buried treasure transfers one item and gold")
		verify(journey.treasure_claimed(buried.chest_id) and not buried.interact(inv,treasure_pos) and inv.bag_count()==before_bag+1,"treasure claim cannot replay")
	if is_instance_valid(guarded):
		verify(not guarded.interact(inv,guarded.global_position),"locked chest cannot transfer")
		var event_id:String=guarded.spec.eventId
		# Use the existing region ledger in this isolated test to simulate completed guards.
		journey.start_random_event(event_id)
		for member in journey._prepared["f0"].members:
			if member.get("eventId","")==event_id and not journey.defeated(member.id):
				journey.record_defeat(member.id)
				journey.complete_random_event(member.id)
		verify(guarded.available(),"all registered guards must be defeated")
		var guarded_before:int=inv.bag_count()
		verify(guarded.interact(inv,guarded.global_position) and inv.bag_count()==guarded_before+1 and not guarded.available(),"guarded chest transfers once")
	verify(is_instance_valid(merchant),"wandering merchant uses reserved enclave")
	if is_instance_valid(merchant):
		var before_gift:int=inv.bag_count()
		verify(merchant.interact(inv,merchant.global_position) and inv.bag_count()==before_gift+1,"merchant gift transferred")
		verify(not merchant.interact(inv,merchant.global_position) and journey.treasure_claimed(merchant.chest_id),"merchant gift cannot replay")
	var champions:Array=journey._prepared["f0"].members.filter(func(m):return m.get("eventKind","")=="wandering_boss")
	verify(not champions.is_empty(),"wandering champion projected")
	if not champions.is_empty():
		var member:Dictionary=champions[0]
		var content:Dictionary=journey._prepared["f0"].creatures[member.id]
		var profile:Dictionary=journey._prepared["f0"].profiles[member.id]
		var probe_enemy:=preload("res://scripts/enemy.gd").new()
		probe_enemy.creature_content=content
		probe_enemy.encounter_profile=profile
		probe_enemy.set_meta("region_spawn_id",member.id)
		root.add_child(probe_enemy)
		probe_enemy.set_physics_process(false)
		verify(content.wanderingBoss and not probe_enemy.boss and probe_enemy.health.maximum==roundi(profile.health)*3,"champion triple health without campaign boss")
		probe_enemy.free()
	verify(scene.inventory == inv and scene.workshop == workshop and scene.player == player,"character authorities unchanged")
	verify(journey.travel.snapshot().discovered == ["town","f0","c0"],"discovered zones recorded without duplicates")
	# All 35 map projections: instantiate at legal technical level and verify path field/gates.
	var all_count := 0
	var field_sizes: Array[String] = []
	var population_count := 0
	var largest_pack:=0
	var event_total:=0
	var canonical_count := 0
	for meta in Bridge.Catalog.list_regions():
		var sample := Bridge.Generator.generate(meta.zoneId,713,meta.minLevel,0)
		var view = View.new()
		if view.configure(sample):
			var start := Vector2i(sample.entrance.x,sample.entrance.y)
			var valid := true
			for point in sample.gates:
				valid = valid and view.distance_tiles(start,Vector2i(point.x,point.y)) >= 0
			var members := Bridge.Population.compose(sample)
			var pack_sizes:Dictionary={}
			var events:Dictionary={}
			for member in members:
				if member.has("eventId"):
					events[member.eventId]=member.eventKind
					if member.archetype not in meta.enemyArchetypes:valid=false
				if "/roam/" in member.id:
					var key:String=str(member.id).get_base_dir()
					pack_sizes[key]=int(pack_sizes.get(key,0))+1
			event_total+=events.size()
			if events.size()>(10 if meta.kind=="field" else 4):valid=false
			for size in pack_sizes.values():
				largest_pack=maxi(largest_pack,int(size))
				if int(size)>scene.REGION_SPAWN_BATCH:valid=false
			var seen := {}
			var bosses := 0
			for member in members:
				var cell := Vector2i(member.x,member.y)
				var vpos: Vector3 = view.position_for_member(member)
				valid = valid and not seen.has(member.id) and view.cell_at(vpos) == cell and view.walkable(cell)
				seen[member.id] = true
				if member.archetype == "jefe": bosses += 1
			var factor := 3 if meta.kind == "field" else 2
			var expected_bosses: int = sample.spawns.filter(func(s): return s.archetype == "jefe").size()
			valid = valid and bosses == expected_bosses and members.size() >= (sample.spawns.size()-bosses)*factor+bosses and members == Bridge.Population.compose(sample)
			if valid: all_count += 1
			population_count += members.size()
			canonical_count += sample.spawns.size()
			if meta.kind == "field": field_sizes.append("%s=%s" % [meta.zoneId,str(view.dimensions_m())])
		view.free()
	verify(all_count == 35,"all 35 layouts supported with deterministic group positions and unique bosses")
	verify(largest_pack>=22 and largest_pack<=scene.REGION_SPAWN_BATCH,"large roaming hordes within activation budget")
	verify(event_total>0,"seeded random event groups generated on free cells")
	print("REGION_SCALE: ",field_sizes," ; members ",population_count," vs ",canonical_count," ; largest pack ",largest_pack)
	player.global_position = scene.region_view.position_for(gate)
	await physics_frame
	var retained_journey = scene.region_journey
	var returned: bool = scene._travel_region("town")
	if not returned and scene._pending_region_gate=="town":
		returned=scene._travel_region("town")
	verify(returned and scene.in_refuge and scene.region_journey == null and scene._world_session==retained_journey and scene.refuge_map.visible,"return to refuge parks active region, keeps session")
	verify(player.progression.snapshot().totalXp >= xp and scene.inventory == inv,"XP/inventory retained")
	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	verify(scene._start_region("f0",713) and scene.region_journey==retained_journey,"same session resumes")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	player.health.damage(player.health.current)
	verify(scene._leave_regions_after_defeat() and scene.in_refuge and player.health.alive(),"defeat returns safely without reward replay")
	print("REGION_GAMEPLAY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
