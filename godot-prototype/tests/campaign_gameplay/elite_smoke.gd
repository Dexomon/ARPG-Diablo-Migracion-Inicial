extends SceneTree
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Progress = preload("res://scripts/campaign_core/campaign_progress.gd")
var checks := 0
var failures := 0
var scene
var player

func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)

func _initialize() -> void: call_deferred("_run")

func move_to(pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	await physics_frame

func gate_to(dest: String) -> bool:
	var matches: Array = scene.region_layout.gates.filter(func(g): return g.toZone == dest)
	if matches.is_empty(): return false
	await move_to(scene.region_view.position_for(matches[0]))
	if scene._interact(): return true
	return scene._interact()

func _run() -> void:
	scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	player = scene.player
	verify(scene.calibrated and scene.in_refuge and scene.campaign != null,"refugio real y diario")
	if scene.campaign == null: quit(1); return
	var c = scene.campaign
	verify(c._state.completed == ["camp-0-arrival"],"el ingreso al Refugio completa llegada")
	verify(not scene._enter_interior("i0") and c._state.revision == 1,"no entrada desde distancia")
	scene._toggle_menu(scene.campaign_panel)
	verify(paused and scene.campaign_panel.panel.visible and scene.campaign_panel._snapshot.quests.size() == 41,"diario B integrado y pausa")
	verify(not scene._campaign_action({"kind":"track","id":"camp-0-interior-1","revision":1}),"objetivo bloqueado no seleccionable")
	verify(scene._campaign_action({"kind":"track","id":"camp-0-interior-0","revision":1}),"objetivo activo seleccionable")
	scene._close_panels()
	verify(not paused and not player.inventory_open,"cierre reanuda simulación")
	var inv = scene.inventory
	var wallet: int = scene.workshop.wallet_gold()
	var xp: float = player.progression.snapshot().totalXp
	# Visit a future interior: the reducer forbids skipping prerequisite order.
	await move_to(scene.RefugeView.LOCATIONS.i3+Vector3(0,.1,0))
	verify(scene._interact() and scene.interior_view.layout.id == "i3" and c._state.revision == 1,"visita prematura no saltea objetivos")
	await move_to(scene.interior_view.exit_marker.global_position)
	verify(scene._interact() and scene.in_refuge,"regreso físico")
	for i in range(4):
		var id := "i%d" % i
		await move_to(scene.RefugeView.LOCATIONS[id]+Vector3(0,.1,0))
		if not scene._interact() or scene.interior_view == null:
			verify(false,"entrada "+id)
			quit(1); return
		verify(scene.interior_view.layout.id == id and c._state.completed.has("camp-0-interior-%d" % i),"visita canónica "+id)
		verify(not scene._leave_interior() and not scene.start_dungeon("crypt") and not scene.switch_character("cazador") and not scene._go_refuge(),"sin teleport desde interior "+id)
		verify(not scene._talk_interior("mapa"),"contacto remoto rechazado "+id)
		if i == 3:
			await move_to(scene.interior_view.markers.mapa.global_position)
			verify(scene._interact() and paused,"E sobre guía abre diario")
			var rev: int = scene._campaign_context_revision
			verify(not scene._campaign_action({"kind":"service","id":"mapa-routes","revision":rev-1}),"contexto obsoleto")
			verify(not scene._campaign_action({"kind":"service","id":"herrero-equipment","revision":rev}),"servicio ajeno rechazado")
			verify(scene._campaign_action({"kind":"service","id":"mapa-routes","revision":rev}) and c._state.completed.has("camp-0-orient"),"consulta física de orientación")
			var before: int = c._state.revision
			verify(not scene._campaign_action({"kind":"service","id":"mapa-routes","revision":rev}),"consulta repetida rechazada")
			verify(c._state.revision == before,"consulta no duplica progreso")
			scene._close_panels()
			verify(not scene._campaign_action({"kind":"service","id":"mapa-routes","revision":rev}),"panel oculto no autoriza")
		await move_to(scene.interior_view.exit_marker.global_position)
		verify(scene._interact() and scene.in_refuge,"salida "+id)
		verify(scene.inventory == inv and player.progression.snapshot().totalXp == xp and scene.workshop.wallet_gold() == wallet,"visitas sin premio artificial "+id)
	await move_to(scene.RefugeView.LOCATIONS.i2+Vector3(0,.1,0))
	verify(scene._interact(),"regreso al gremio")
	await move_to(scene.interior_view.markers.tablon.global_position)
	verify(scene._interact() and c._state.completed.has("camp-0-brief"),"encargo del Capitán al contacto")
	verify(scene._campaign_snapshot().dialogue.id == "camp-0-brief","diálogo canónico")
	var ctx: int = scene._campaign_context_revision
	verify(scene._campaign_action({"kind":"dialogue","id":"camp-0-brief","choice":"close","revision":ctx}),"cierre de conversación")
	verify(not scene._campaign_action({"kind":"dialogue","id":"camp-0-brief","choice":"close","revision":ctx}),"cierre duplicado rechazado")
	scene._close_panels()
	await move_to(scene.interior_view.exit_marker.global_position)
	verify(scene._interact(),"salir del gremio")
	await move_to(scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0))
	verify(scene._start_region("f0",713) and c._state.completed.has("camp-0-field"),"entrada real a los campos")
	if scene.region_journey == null: quit(1); return
	var enemies: Array = get_nodes_in_group("enemies").filter(func(n): return n.get_parent() == scene._zone and n.health.alive())
	for e in enemies: e.set_physics_process(false)
	verify(enemies.size() >= 40,"cuarenta blancos reales en los campos")
	if enemies.size() < 40: quit(1); return
	var first = enemies[0]
	scene._on_enemy_defeated(first)
	verify(c._state.progress.get("camp-0-field-defeats",0)==0,"actor vivo no cuenta")
	for i in range(40): enemies[i].receive_hit(enemies[i].health.current)
	verify(c._state.completed.has("camp-0-field-defeats") and c._state.progress["camp-0-field-defeats"]==40,"40 bajas reales avanzan el objetivo")
	var before: int = c._state.revision
	scene._on_enemy_defeated(first)
	verify(c._state.revision == before,"baja duplicada no avanza")
	verify(await gate_to("c0"),"entrada física cueva")
	var cave: Array = get_nodes_in_group("enemies").filter(func(n): return n.get_parent() == scene._zone and n.health.alive())
	for e in cave: e.set_physics_process(false)
	verify(cave.size() >= 15,"quince actores en cueva")
	if cave.size() < 15: quit(1); return
	for i in range(15): cave[i].receive_hit(cave[i].health.current)
	verify(c._state.completed.has("camp-0-cave-defeats") and c.current().id == "camp-0-elites","15 bajas reales y objetivo élite siguiente")
	var authority := {"characterId":c._state.characterId,"activeCharacterId":c._state.characterId,"events":c._ledger}
	verify(Progress.validate(c._state,authority),"replay externo verifica recibos")
	verify(not scene.region_journey.Catalog.get_region("f0").enemyArchetypes.has("élite"),"brecha de contenido: no inventar élites del Acto I")
	verify(await gate_to("f0"),"regreso al campo")
	verify(await gate_to("town") and scene.in_refuge and scene.campaign == c and c.current().id == "camp-0-elites","regreso conserva progreso de sesión")
	verify(scene.inventory == inv,"mismo inventario y personaje")
	verify(not scene.save_character(),"modo no-save no escribe")
	await move_to(scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0))
	verify(scene._start_region("f0",713),"nueva expedición para élites")
	var elites: Array = get_nodes_in_group("enemies").filter(func(n): return n.get_parent() == scene._zone and n.health.alive() and n.has_meta("campaign_elite_id"))
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	verify(elites.size()==3,"tres reemplazos contextuales reales en semilla 713")
	if elites.size()!=3: quit(1); return
	for e in elites:
		verify(e.encounter_profile.archetype=="élite" and e.creature_content.archetype=="élite","perfil y criatura élite real")
	elites[0].receive_hit(elites[0].health.current)
	verify(c._state.progress.get("camp-0-elites",0)==1,"primera baja real")
	var checkpoint: Dictionary = c.export_checkpoint()
	var restored = c.get_script().new()
	verify(restored.configure(c._state.characterId,JSON.parse_string(JSON.stringify(checkpoint))),"restauración de binding y recibo")
	verify(restored.export_checkpoint()==checkpoint,"JSON conserva bindings congelados")
	var forged: Dictionary = checkpoint.duplicate(true)
	forged.eliteBindings[0].creatureId="invalid"
	verify(not c.get_script().new().configure(c._state.characterId,forged),"binding alterado rechazado")
	var old_seed: int = scene.region_layout.seed
	verify(await gate_to("town"),"regresar tras una derrota")
	scene.campaign=restored
	c=restored
	await move_to(scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0))
	verify(scene._start_region("f0",999),"reentrada con seed solicitada distinta")
	verify(scene.region_layout.seed==old_seed,"el layout de reserva permanece congelado")
	elites=get_nodes_in_group("enemies").filter(func(n): return n.get_parent()==scene._zone and n.health.alive() and n.has_meta("campaign_elite_id"))
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	verify(elites.size()==2,"sólo pendientes reaparecen como élite")
	for e in elites: e.receive_hit(e.health.current)
	verify(c.current().id=="camp-0-boss" and c._state.progress.get("camp-0-elites",0)==3,"tres bajas distintas abren jefe")
	verify(await gate_to("l0"),"guarida real")
	var bosses: Array=get_nodes_in_group("enemies").filter(func(n): return n.get_parent()==scene._zone and n.health.alive() and n.boss)
	verify(bosses.size()==1,"único jefe canónico")
	if bosses.size()!=1: quit(1); return
	bosses[0].receive_hit(bosses[0].health.current)
	verify(c.current().id=="camp-0-report","jefe real abre informe")
	scene._toggle_menu(scene.codex)
	verify(paused and scene.codex.panel.visible and scene.codex._valid_data,"códice B abre con autoridad real")
	verify(scene.codex._unlocked.has("bestiary/forest-rey-esqueleto"),"jefe auténtico aparece en el códice")
	scene._close_panels()
	verify(not paused,"cerrar códice restaura simulación")

	verify(await gate_to("f0") and await gate_to("town"),"regreso real al Refugio")
	await move_to(scene.RefugeView.LOCATIONS.i2+Vector3(0,.1,0))
	verify(scene._interact(),"entrar al gremio")
	await move_to(scene.interior_view.markers.tablon.global_position)
	verify(scene._interact() and c.current().id=="camp-1-brief","Acto I técnico completo")
	print("ELITE_GAMEPLAY %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
