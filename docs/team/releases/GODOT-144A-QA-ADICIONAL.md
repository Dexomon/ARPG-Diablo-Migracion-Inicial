# GODOT-144A — QA adicional en ensamblado exacto

21/12/2026 ART, Programador A. Fuente `7a4f4fad9297a5d54dc10364742884fc4afcf76f`; base publicación 143A.2 `cd5bcc4019320fa15dbe500acdf8dcdff65b7dd8`; árbol del montaje local `8431a6cf32420d63a67445cd7042efebe2bc5224`, 3127 archivos de manifiesto. Se compararon las 23 rutas contra lo probado, bytes idénticos.

## Resultados reales, Godot 4.8 headless, perfiles descartables
- Importación del ensamblado exacto: sin errores de parser.
- `tests/integration_qa_v2/admin_normal_a.gd`: 41/41 en el montaje exacto. Prueba lógica, controles, viaje, puerta, equipo, runas, Atlas, Paragon, durabilidad, guardado.
- `admin_geometry.gd`: 18/18; 960×540, 1280×720, 1920×1080, misma Arena y pausa, ambas acciones accesibles mediante scroll, volver fijo, HUD restaurado. No es evaluación visual GPU.
- `admin_classes.gd`: 49/49; 7 clases, secuencia 1→25→70→1→70→1, mismo actor/inventario, disco previo intacto. Probar sólo con perfil aislado.
- `admin_travel_tour.gd`: 72/72; las 35 regiones se generaron y visitaron desde Admin a nivel 1, HUD y actor normales, vuelta al Refugio. No prueba completado de misiones ni rendimiento.
- `tests/ui/ux_admin_smoke.gd` legado: 49/49 con `-- --isolated-ux-test --legacy-title`. Primera ejecución sin `--legacy-title` era inválida porque el título moderno no crea controles legado; no es fallo de runtime nuevo, la ruta de QA interna aún funciona.
- 37 scripts Python de validación previos sin errores. Gate oficial 50849872740 aún separado. Auditoría extendida anterior 50842015070 llegó a fallo preexistente 095B parity f0 expanded; B181 mantiene diagnóstico, no ocultar ni modificar hashes.

## Reproducción
Guardar los scripts de abajo fuera del proyecto, ejecutar desde copia del montaje con `godot --headless --editor --path "$PROJECT" --import`, y para cada script usar directorios nuevos y aislados:
```sh
QA=$(mktemp -d)
mkdir -p "$QA/data" "$QA/config" "$QA/cache"
XDG_DATA_HOME="$QA/data" XDG_CONFIG_HOME="$QA/config" XDG_CACHE_HOME="$QA/cache" godot --headless --path "$PROJECT" --script "$SCRIPT"
```
No ejecutar sobre perfiles reales ni promover estos scripts adicionales sin revisión A. No alteran el runtime.

## admin_geometry.gd
```gdscript
extends SceneTree
var fails:=0
var checks:=0
func _initialize()->void: _run.call_deferred()
func check(ok:bool, msg:String)->void:
	checks+=1
	if ok: print("PASS: "+msg)
	else: fails+=1; push_error("FAIL: "+msg)
func _run()->void:
	var a=load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(a)
	current_scene=a
	await physics_frame
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=dims
		await process_frame
		a._toggle_menu(a.pause_menu)
		a.pause_menu._admin_button.pressed.emit()
		for i in 4: await process_frame
		var panel:PanelContainer=a.pause_menu.panel
		var menu=a.pause_menu._admin
		var scroll:=menu.get_parent().get_parent() as ScrollContainer
		var viewport:=Rect2(Vector2.ZERO,root.get_visible_rect().size)
		check(menu.visible and paused and current_scene==a and viewport.encloses(panel.get_global_rect()),"admin fits and normal Arena "+str(dims))
		for button in [menu._apply_button,menu._travel_button]:
			scroll.ensure_control_visible(button)
			for i in 3: await process_frame
			var rect:Rect2=button.get_global_rect()
			check(scroll.get_global_rect().grow(1).encloses(rect),"action accessible "+button.text+" "+str(dims)+" "+str(rect))
		check(panel.get_global_rect().encloses(a.pause_menu._dismiss.get_global_rect()),"fixed back visible "+str(dims))
		a.pause_menu._dismiss.pressed.emit()
		await process_frame
		check(a.pause_menu._home.visible and not menu.visible and paused,"back returns to pause "+str(dims))
		a._close_panels()
		await process_frame
		check(not paused and a.hud._root.visible,"resume restores HUD "+str(dims))
	print("ADMIN_GEOMETRY ",checks-fails,"/",checks)
	a.queue_free()
	await process_frame
	await process_frame
	quit(1 if fails else 0)
```

## admin_classes.gd
```gdscript
extends SceneTree
const Classes=preload("res://scripts/character/class_catalog.gd")
var fails:=0
var checks:=0
func _initialize()->void: _run.call_deferred()
func check(ok:bool,msg:String)->void:
	checks+=1
	if ok: print("PASS: "+msg)
	else: fails+=1; push_error("FAIL: "+msg)
func _run()->void:
	for cls in Classes.IDS:
		ProjectSettings.set_setting("edran/session_character_id","")
		ProjectSettings.set_setting("edran/session_class",cls)
		var a=load("res://scenes/refuge_start.tscn").instantiate()
		root.add_child(a)
		current_scene=a
		await physics_frame
		check(a.calibrated and a.selected_class==cls and a.inventory.level==1,"normal fresh "+cls)
		a._toggle_menu(a.pause_menu)
		a.pause_menu._admin_button.pressed.emit()
		var actor=a.player
		var inv=a.inventory
		for lvl in [25,70,1,70,1]:
			var response:Dictionary=a._admin_request({"kind":"settings","level":lvl,"difficulty":2,"unlock":lvl>=25})
			check(response.ok and a.inventory.level==lvl and actor.progression.snapshot().level==lvl and a.player==actor and a.inventory==inv and not a._save_allowed,"level %d %s"%[lvl,cls])
		var saved:Array=a.profile_store.candidates()
		check(not saved.is_empty() and saved[0].profile.progression.level==1 and not a.save_character(),"normal prior checkpoint "+cls)
		a._close_panels()
		current_scene=null
		a.queue_free()
		await process_frame
		await process_frame
	print("ADMIN_CLASSES ",checks-fails,"/",checks)
	quit(1 if fails else 0)
```

## admin_travel_tour.gd
```gdscript
extends SceneTree
const Catalog=preload("res://scripts/region_core/region_catalog.gd")
var fails:=0
var checks:=0
func _initialize()->void: _run.call_deferred()
func check(ok:bool,msg:String)->void:
	checks+=1
	if ok: print("PASS: "+msg)
	else: fails+=1; push_error("FAIL: "+msg)
func _run()->void:
	var a=load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(a)
	current_scene=a
	await physics_frame
	var actor=a.player
	var inv=a.inventory
	a._toggle_menu(a.pause_menu)
	a.pause_menu._admin_button.pressed.emit()
	check(a._admin_request({"kind":"settings","level":1,"difficulty":0,"unlock":true}).ok,"activate all regions at level 1")
	for region in Catalog.list_regions():
		if not a.pause_menu.panel.visible:
			a._toggle_menu(a.pause_menu)
			a.pause_menu._admin_button.pressed.emit()
		var zone:String=region.zoneId
		var res:Dictionary=a._admin_request({"kind":"travel","zone":zone,"seed":888,"reset":false})
		await process_frame
		check(res.ok and a.region_journey!=null and a.region_journey.zone()==zone and current_scene==a and not a.in_refuge,"normal region "+zone)
		check(a.player==actor and a.inventory==inv and inv.level==1 and a.hud._root.visible and not a._save_allowed and not paused,"same character and HUD "+zone)
		if not res.ok:print(res)
	a._toggle_menu(a.pause_menu)
	a.pause_menu._admin_button.pressed.emit()
	check(a._admin_request({"kind":"travel","zone":"town","seed":888,"reset":false}).ok and a.in_refuge and a.player==actor,"refuge return normal")
	print("ADMIN_TRAVEL_TOUR ",checks-fails,"/",checks)
	a.queue_free()
	await process_frame
	await process_frame
	quit(1 if fails else 0)
```
