extends SceneTree
## Partida normal, con el mismo personaje y generación reproducible para cada reto.
const TEMPLATES={"ruin-research":"ruin","timed-signals":"tower","search-rescue":"shelter",
	"watch-defense":"tower","elite-watch":"tower","elite-camp":"camp","timed-patrol":"camp"}
var checks:=0
var failures:=0
var arena
var d
var c
var site:String

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("Desafíos · "+label)

func _initialize()->void:_run.call_deferred()

func _open(id:String)->bool:
	site="site/"+arena.region_journey.zone()+"/"+TEMPLATES[id]
	d=arena.discovery
	c=d.challenges
	for mob in get_nodes_in_group("enemies"):mob.set_physics_process(false)
	arena.player.global_position=d._site_nodes[site].global_position
	if not arena._interact_discovery():return false
	var index:int=-1
	for i in c.choices.size():
		if c.choices[i].template==id:index=i
	if index==-1:
		print("No disponible ",id," · ",c.choices.map(func(x):return x.template))
		return false
	var item:Dictionary=c.choices[index]
	check(not c.accept(item.id,item.revision-1),"revisión ajena")
	check(not c.accept(item.id+"/inventado",item.revision),"candidato inexistente")
	if id=="elite-watch":
		var still_alive:Array=[]
		for actor in c._available(site).values():
			if actor.encounter_profile.archetype=="élite":
				still_alive.append(actor)
				actor.set_meta("campaign_elite_id","reservado-qa")
		check(not still_alive.is_empty() and not c.accept(item.id,item.revision),"revalidar élites reservadas después de abrir la oferta")
		for actor in still_alive:actor.remove_meta("campaign_elite_id")
	var pos:Vector3=arena.player.global_position
	arena.player.global_position+=Vector3.RIGHT*9
	check(not c.accept(item.id,item.revision),"oferta sin contacto")
	arena.player.global_position=pos
	if d._hud._options.get_child_count()<=index+1:return false
	var button:Button=d._hud._options.get_child(index+1)
	check(button.is_visible_in_tree() and button.text.begins_with(item.title),"botón real "+id)
	button.pressed.emit()
	if not c.active():return false
	check(not c.accept(item.id,item.revision) and d.snapshot().is_empty(),"sin doble aceptación")
	check(c._row.templateId==id,"plantilla elegida")
	var before:Dictionary=c._run.snapshot()
	paused=true
	d.advance(150)
	check(c._run.snapshot()==before and d.interact()=="","pausa sin consumo")
	paused=false
	d.advance(.125)
	check(c._run.snapshot().remainingMs==before.remainingMs-125,"reloj de simulación")
	return true

func _complete(id:String)->void:
	var started:=_open(id)
	check(started,"inicio "+id)
	if not started:return
	for i in 14:
		if not c.active():break
		var kind:String=c._phase.kind
		if kind=="defeat":
			var targets:Array=c._reserved.values()
			check(not targets.is_empty(),"reserva no vacía")
			if targets.is_empty():break
			var enemy=targets[0]
			check(not d.record_defeat(enemy),"enemigo vivo rechazado")
			check(c._phase.archetype=="" or enemy.encounter_profile.archetype==c._phase.archetype,"arquetipo real")
			enemy.receive_hit(enemy.health.current+enemy.shield_remaining)
			check(not d.record_defeat(enemy),"baja repetida rechazada")
		else:
			if c._markers.is_empty():check(false,"sin marcador "+id);break
			var marker:Node3D=c._markers.values()[0]
			arena.player.global_position=marker.global_position
			check(arena._interact_discovery(),"contacto "+kind)
			if kind=="rescue":
				var progress:int=c._run.snapshot().progress
				arena.player.global_position+=Vector3.RIGHT*12
				d.advance(2.)
				check(c._run.snapshot().progress==progress,"no rescatar a distancia")
				arena.player.global_position=d._site_nodes[site].global_position
				d.advance(2.)
	check(c.result.get("state")=="completed" and arena.region_journey.site_result(site)=="success","resultado "+id)
	check(c._markers.is_empty() and d._combat_targets.is_empty() and c._reserved.is_empty(),"limpieza "+id)
	arena.player.health.current=arena.player.health.maximum-1
	arena.player.global_position=d._site_nodes[site].global_position
	check(d.interact().contains("Completado") and arena.player.health.current<arena.player.health.maximum,"recibo único "+id)
	print("LIVE_CHALLENGE ",id," ",c.result.get("state","incompleto"))

func _run()->void:
	arena=load("res://scenes/refuge_start.tscn").instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	arena.player.global_position=arena.RefugeView.LOCATIONS.world+Vector3.UP*.1
	if not arena._start_region("f0",713):quit(1);return
	await physics_frame
	_complete("ruin-research")
	arena.player.global_position=d._site_nodes["site/f0/tower"].global_position
	d.interact()
	check(c.choices.is_empty(),"sin desafío de dificultad superior en Normal")
	check(d._hud.panel.visible and d._hud._accept.visible,"oferta original visible en Normal")
	check(arena._admin_settings(29,2,false,false).ok,"nivel de prueba")
	for id in TEMPLATES:
		if id=="ruin-research":continue
		if not arena._admin_travel("h2",10,true).ok:quit(1);return
		await physics_frame
		_complete(id)
	for reason in ["timeout","abandon","travel"]:
		if not arena._admin_travel("h2",10,true).ok:quit(1);return
		await physics_frame
		if not _open("timed-signals"):check(false,"cancelación "+reason);break
		match reason:
			"timeout":d.advance(45.)
			"abandon":d._hud._abandon.pressed.emit()
			"travel":d.cancel()
		check(c.result.get("state")==reason and c._markers.is_empty() and arena.region_journey.site_result(site)=="failure","terminación "+reason)
	print("CHALLENGE_A ",checks-failures,"/",checks," errors=",failures)
	arena.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures==0 else 1)
