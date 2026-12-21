# GODOT-143A.2 — QA complementaria de continuidad, 21/12/2026

Fuente candidata exacta: 9a341bcba4a6798c5acb4d9f91360a64bc987210, #554; gate 50842015070. QA de Godot 4.8 local, headless y perfiles descartables, no equivalente a prueba Windows ni CI 4.7.2. No modifica el candidato que CI está validando.

- Ensamblado oficial local 3119 entradas, 46 cambios (44 fuentes, manifiesto y nota). Todos los paths fuente modificados que son código/tests/assets fueron byte-idénticos al árbol probado; la única diferencia de stage es la adenda documental GODOT-143A.md.
- Repetición de los 37 programas Python en tests/integration_qa_v2: 37 códigos 0.
- region_world_tour_smoke: 159/159, recorrido y marcadores reales de mapa y acceso técnico a 5 bandas; NO afirma orden narrativo. 
- Prueba temporal complementaria sobre elite_smoke.gd: 67/67. Tras una baja real y dos pendientes, filtra copia de perfil sin tocar reservas VIVAS, reabre checkpoint por configure, mantiene una baja, no congela seed previa, reserva dos blancos en nuevo layout 999. No se afirma prueba manual de cerrar/reiniciar proceso.
- Prueba temporal complementaria sobre region_gameplay_smoke.gd: 76/76. Tras reclamar tesoro enterrado/cofre/mercader, los tres IDs permanecen reclamados y no se materializan sus cofres al volver del refugio.
- Aún pendiente: prueba gráfica Windows, rendimiento/memoria de sesión larga, reabrir juego con perfil real descartable, interfaz venta y retorno. Gate por separado.

## Reproducción de los dos probes scratch
Aplicar estos diffs SOLO en copia desechable de la fuente exacta y usar nombres scratch, sin incorporar a runtime ni a gate en curso. Ejecutar con XDG_DATA_HOME, XDG_CONFIG_HOME y XDG_CACHE_HOME separados, `godot --headless --path . --script res://tests/...scratch.gd`. Los tests aprovechan escenas y autoridades reales; las guardias del cofre utilizan el fixture preexistente del smoke. Los probes terminan en su propio resultado.

```diff
--- tests/campaign_gameplay/elite_smoke.gd
+++ tests/campaign_gameplay/elite_reopen_a_scratch.gd
@@ -127,6 +127,22 @@
 		verify(e.encounter_profile.archetype=="élite" and e.creature_content.archetype=="élite","perfil y criatura élite real")
 	elites[0].receive_hit(elites[0].health.current)
 	verify(c._state.progress.get("camp-0-elites",0)==1,"primera baja real")
+	var export_profile := {"campaign":c.export_checkpoint()}
+	var mem = load("res://scripts/integration_c/encargo_field_memory.gd")
+	mem.journal_only(export_profile)
+	verify(export_profile.campaign.eliteBindings.size()==1 and c.elites.bindings.size()==3,"filter real claimed binding without altering live reserves")
+	var reopened = c.get_script().new()
+	verify(reopened.configure(c._state.characterId,JSON.parse_string(JSON.stringify(export_profile.campaign,"",false,true))),"real mixed elite checkpoint reload")
+	verify(reopened._state.progress.get("camp-0-elites",0)==1 and reopened.elites.frozen("f0").is_empty(),"claimed progress survives and old seed not pinned")
+	var gen = load("res://scripts/region_core/region_generator.gd")
+	var layout: Dictionary = gen.generate("f0",999,scene.region_layout.level,scene.region_layout.difficultyIndex)
+	var offer: Dictionary = reopened.elites.offer(reopened,layout)
+	verify(offer.get("allowed",false) and offer.get("placements",[]).size()==2,"fresh layout reserves remaining two")
+	var candidate: Dictionary = reopened.elites.binding_candidate(reopened,layout,offer)
+	verify(candidate.get("bindings",[]).size()==3,"two new distinct reservations plus proof")
+	print("FIELD ELITE REOPEN CHECKS: ",checks-failures,"/",checks)
+	quit(1 if failures else 0)
+	return
 	var checkpoint: Dictionary = c.export_checkpoint()
 	var restored = c.get_script().new()
 	verify(restored.configure(c._state.characterId,JSON.parse_string(JSON.stringify(checkpoint))),"restauración de binding y recibo")
```

```diff
--- tests/region_gameplay_smoke.gd
+++ tests/region_chest_reopen_a_scratch.gd
@@ -188,6 +188,10 @@
 		var before_gift:int=inv.bag_count()
 		verify(merchant.interact(inv,merchant.global_position) and inv.bag_count()==before_gift+1,"merchant gift transferred")
 		verify(not merchant.interact(inv,merchant.global_position) and journey.treasure_claimed(merchant.chest_id),"merchant gift cannot replay")
+	var claimed_ids: Array = []
+	for t in [buried,guarded,merchant]:
+		if is_instance_valid(t) and journey.treasure_claimed(t.chest_id): claimed_ids.append(t.chest_id)
+	verify(claimed_ids.size()==3,"three claimed treasures before town")
 	var champions:Array=journey._prepared["f0"].members.filter(func(m):return m.get("eventKind","")=="wandering_boss")
 	verify(not champions.is_empty(),"wandering champion projected")
 	if not champions.is_empty():
@@ -264,6 +268,8 @@
 	verify(player.progression.snapshot().totalXp >= xp and scene.inventory == inv,"XP/inventory retained")
 	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
 	verify(scene._start_region("f0",713) and scene.region_journey==retained_journey,"same session resumes")
+	for tid in claimed_ids:
+		verify(retained_journey.treasure_claimed(tid) and not scene.regional_treasures.has(tid),"claimed treasure absent on return "+tid)
 	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
 	player.health.damage(player.health.current)
 	verify(scene._leave_regions_after_defeat() and scene.in_refuge and player.health.alive(),"defeat returns safely without reward replay")
```

