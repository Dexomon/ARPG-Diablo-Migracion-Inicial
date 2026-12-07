extends SceneTree
## Prueba de integración UI sobre montaje #50 + 002E. No toca partidas reales.
const Classes = preload("res://scripts/character/class_catalog.gd")
const Dungeons = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
var total := 0
var failures := 0
var selected_character := ""
var prepare_count := 0
var leave_count := 0
var prepared := ""
var scene: Node

func check(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS: ", label)
	else:
		failures += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	call_deferred("_run")

func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func _button_with(node: Node, caption: String) -> Button:
	for child in node.get_children():
		if child is Button and child.text == caption: return child
		var match_button := _button_with(child, caption)
		if match_button != null: return match_button
	return null

func _scroll_to(control: Control) -> void:
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(control)
		parent = parent.get_parent()
	await _settle()

func _click_at(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await _settle()

func _click(control: Control) -> void:
	await _scroll_to(control)
	await _click_at(control.get_global_rect().get_center())

func _click_item(items: ItemList, i: int) -> void:
	await _scroll_to(items)
	await _click_at(items.get_global_transform_with_canvas() * items.get_item_rect(i).get_center())

func _common(menu, label: String) -> void:
	check(menu.panel is PanelContainer and menu.process_mode == Node.PROCESS_MODE_ALWAYS, label + " CanvasLayer/panel compatible")
	check(not menu.panel.visible and menu.toggle(), label + " abre")
	await _settle()
	var r: Rect2 = root.get_visible_rect()
	var p: Rect2 = menu.panel.get_global_rect()
	check(r.encloses(p) and p.size.x > 400 and p.size.y > 300, label + " dentro viewport " + str(p))
	var focus := root.gui_get_focus_owner()
	check(focus != null and (menu.panel == focus or menu.panel.is_ancestor_of(focus)), label + " foco teclado")
	check(menu.panel.theme.get_color("font_color","Label") == Style.INK, label + " tema local")
	check(paused, label + " no cambia pausa")
	var shortcut: Button = menu.panel.get_child(0).get_child(0).get_child(1)
	check(shortcut.size.x >= 50 and p.encloses(shortcut.get_global_rect()), label + " cierre fijo y legible")
	var buttons: Array[Node] = menu.panel.find_children("*", "Button", true, false)
	check(buttons.all(func(b): return b.custom_minimum_size.y >= 44), label + " botones mínimos 44px")

func _close(menu, label: String) -> void:
	check(not menu.toggle() and not menu.panel.visible, label + " cierra")
	await _settle()
	var focus := root.gui_get_focus_owner()
	check(focus == null or (focus != menu.panel and not menu.panel.is_ancestor_of(focus)), label + " libera foco")

func _run() -> void:
	root.size = Vector2i(1280,720)
	scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	if not scene.calibrated or scene.cube_panel == null or scene.paragon_panel == null:
		check(false, "montaje 002E requerido")
		_finish()
		return
	paused = true
	var position_before: Vector3 = scene.player.global_position
	var hp_before: float = scene.player.health.current
	await _workshop()
	await _cube_locked()
	await _paragon_and_cube()
	await _classes()
	await _dungeons()
	check(paused and scene.player.global_position == position_before and scene.player.health.current == hp_before, "simulación intacta durante pausa manual")
	# El modo stretch del proyecto conserva el viewport lógico al reducir ventana.
	root.size = Vector2i(960,540)
	await _settle()
	for menu in [scene.workshop_panel, scene.cube_panel, scene.paragon_panel, scene.class_panel, scene.dungeon_panel]:
		menu.toggle()
		await _settle()
		check(root.get_visible_rect().encloses(menu.panel.get_global_rect()), "encuadre tras resize")
		menu.toggle()
	paused = false
	_finish()

func _workshop() -> void:
	var w = scene.workshop_panel
	await _common(w, "Taller")
	var before: Dictionary = scene.workshop.snapshot()
	check(w.pieces.item_count == before.shop.items.size() and w.pieces.max_columns == 2 and w._tabs.get_tab_count() == 4, "taller cuadrícula y cuatro categorías")
	for i in range(w.pieces.item_count):
		check(w.pieces.get_item_metadata(i) == before.shop.items[i].original.id, "pieza ID original")
	for i in range(w.gems.item_count):
		check(w.gems.get_item_metadata(i) == before.shop.loose[i].id, "gema ID original")
	w._tabs.current_tab = 1
	await _settle()
	await _click_item(w.pieces, 0)
	check(w.pieces.get_selected_items() == PackedInt32Array([0]) and w.details.text.contains("Estrellas: 0/5"), "clic tarjeta selecciona y muestra detalle")
	var star := _button_with(w.panel, "Estrella +1")
	check(star != null and star.custom_minimum_size.y >= 44, "botón 44px")
	var old_wallet: Dictionary = scene.workshop.snapshot()
	await _click(star)
	check(scene.workshop.snapshot() == old_wallet and not w.confirm.disabled and w.message.text.contains("Coste:"), "clic cotiza sin gasto")
	w.panel.hide() # A cierra directamente (no toggle)
	w.toggle()
	await _settle()
	check(w.confirm.disabled and scene.workshop.snapshot() == old_wallet, "ocultar invalida confirmación")
	await _click(star)
	await _click(w.confirm)
	var id: String = w.pieces.get_item_metadata(w.pieces.get_selected_items()[0])
	check(scene.workshop.inspect(id).stars == 1 and w.details.text.contains("Estrellas: 1/5"), "confirmación real ejecuta 1 estrella")
	var after: Dictionary = scene.workshop.snapshot()
	check(after != old_wallet and w.confirm.disabled, "una transacción, confirmación consumida")
	w._confirm_operation()
	check(scene.workshop.snapshot() == after, "confirm repetido no duplica")
	w._tabs.current_tab = 0
	await _settle()
	w.gems.deselect_all()
	var insert := _button_with(w.panel, "Insertar")
	await _click(insert)
	check(w.confirm.disabled and scene.workshop.snapshot() == after, "insert sin gema no cotiza ni muta")
	var ruby_ids: Array = []
	for i in range(w.gems.item_count):
		if str(w.gems.get_item_metadata(i)).begins_with("training-ruby-"):
			w.gems.select(i, false)
			ruby_ids.append(w.gems.get_item_metadata(i))
	check(ruby_ids.size() == 3, "tres rubíes iniciales")
	await _click(_button_with(w.panel, "Combinar 3 gemas iguales"))
	check(scene.workshop.snapshot() == after and not w.confirm.disabled and w.message.text.contains("no hay cotización"), "combinar sin cotización disponible pide confirmación")
	await _click(w.confirm)
	var combined: Dictionary = scene.workshop.snapshot()
	check(combined.shop.loose.size() == after.shop.loose.size()-2 and combined.shop.loose.any(func(g): return g.type == "rubi" and g.rank == 2), "combinación delegada al núcleo")
	w._confirm_operation()
	check(scene.workshop.snapshot() == combined, "combinación no duplicada")
	check(w.panel.get_global_rect().encloses(w.wallet.get_global_rect()), "wallet permanece visible tras scroll")
	await _close(w, "Taller")

func _cube_locked() -> void:
	var c = scene.cube_panel
	await _common(c, "Cubo")
	check(c.powers.item_count == 21 and c.powers.max_columns == 2 and c._tabs.get_tab_count() == 4, "21 poderes y cuatro secciones")
	var real_catalog: Array = scene.workshop.cube_catalog()
	for i in range(c.powers.item_count):
		check(c.powers.get_item_metadata(i) == real_catalog[i].id, "poder ID canónico")
	check(c._buttons.distill.disabled and c.budget_label.text.contains("nivel 70"), "nivel bloquea receta con razón")
	await _click_item(c.powers, 0)
	check(c._power_detail.text.contains(real_catalog[0].name) and c._power_detail.text.contains("Bloqueado"), "detalle poder bloqueado")
	c._tabs.current_tab = 1
	await _settle()
	var before: Dictionary = scene.workshop.snapshot()
	await _click(c._buttons.distill)
	check(scene.workshop.snapshot() == before and c._pending.is_empty(), "clic receta bloqueada sin efecto")
	await _close(c, "Cubo")

func _paragon_and_cube() -> void:
	var p = scene.paragon_panel
	await _common(p, "Paragon")
	check(p.buttons.ofensiva[0].disabled and p.title.text.contains("0 puntos libres"), "bloqueado antes de nivel 70")
	await _close(p, "Paragon")
	# Configuración de fixture con las autoridades reales, no regalos de UI.
	var xp := 0.0
	for level in range(1,70): xp += scene.player.progression._required(level,0)
	check(not scene.player.progression.grant("ui-fixture-level",xp).is_empty(), "fixture nivel máximo")
	var rank_xp := 0.0
	for rank in range(12): rank_xp += scene.player.progression._required(70,rank)
	check(not scene.player.progression.grant("ui-fixture-paragon",rank_xp).is_empty(), "fixture puntos")
	await _common(p, "Paragon habilitado")
	var free: int = scene.paragon.available()
	check(free >= 12 and p.title.text.contains("%d puntos libres" % free), "puntos separados")
	await _click(p.buttons.ofensiva[1])
	check(scene.paragon.snapshot().ofensiva == 10 and scene.paragon.available() == free-10, "+10 autoridad única")
	await _click(p.buttons.defensiva[0])
	check(scene.paragon.snapshot().defensiva == 1 and scene.paragon.available() == free-11, "+1 autoridad única")
	check(p.buttons.ofensiva[1].disabled, "límite +10")
	await _click(p._reset)
	check(scene.paragon.available() == free and scene.paragon.snapshot().values().all(func(n): return n == 0), "redistribución autoridad")
	await _close(p, "Paragon habilitado")
	scene.workshop.difficulty = 3
	var c = scene.cube_panel
	await _common(c, "Cubo habilitado")
	c._tabs.current_tab = 1
	await _settle()
	var before: Dictionary = scene.workshop.snapshot()
	check(not c._buttons.distill.disabled, "receta desbloqueada")
	await _click(c._buttons.distill)
	check(scene.workshop.snapshot() == before and c.status.text.contains("confirmar"), "Cubo primera cotización")
	c._tabs.current_tab = 2
	c._tabs.current_tab = 1
	await _settle()
	await _click(c._buttons.distill)
	check(scene.workshop.snapshot() == before, "cambio pestaña cancela confirmación")
	await _click(c._confirm)
	check(scene.workshop.snapshot().economy.stock.shards == before.economy.stock.shards + 2, "Cubo confirmación explícita real")
	var after: Dictionary = scene.workshop.snapshot()
	await _click(c._buttons.distill)
	check(scene.workshop.snapshot() == after, "tercer clic sólo nueva cotización")
	check(c.panel.get_global_rect().encloses(c.budget_label.get_global_rect()) and c.panel.get_global_rect().encloses(c.funds.get_global_rect()), "fondos y presupuesto fijos")
	await _close(c, "Cubo habilitado")

func _classes() -> void:
	var c = scene.class_panel
	c.has_checkpoint = func(id): return id == "cazador"
	c.select_character = func(id): selected_character = id; return true
	await _common(c, "Personajes")
	check(c.options.item_count == 7 and c.options.max_columns == 2 and c.confirm.disabled, "7 tarjetas, actual bloqueado")
	for i in range(7):
		check(c.options.get_item_metadata(i) == Classes.IDS[i] and c.options.get_item_icon(i) != null, "metadata y distintivo clase")
	# Teclado real en ItemList con foco: ui_right selecciona siguiente tarjeta.
	var key := InputEventKey.new()
	key.keycode = KEY_RIGHT
	key.pressed = true
	root.push_input(key, true)
	await _settle()
	check(c.options.get_selected_items() == PackedInt32Array([1]), "navegación teclado en cuadrícula")
	key.pressed = false
	root.push_input(key, true)
	await _click_item(c.options, 1)
	check(c.details.text.contains("Cazador") and c.message.text.contains("Archivo existente") and not c.confirm.disabled, "detalle y checkpoint seleccionados")
	await _click(c.confirm)
	check(selected_character == "", "primer clic no cambia")
	await _click_item(c.options, 2)
	await _click(c.confirm)
	check(selected_character == "", "selección cancela pendiente")
	await _click(c.confirm)
	check(selected_character == "arcanista" and scene.selected_class == "guerrero", "segundo clic callback exacto, sin cambiar identidad directo")
	await _close(c, "Personajes")

func _dungeons() -> void:
	var d = scene.dungeon_panel
	d.prepare = func(id): prepared = id; prepare_count += 1; return true
	d.leave = func(): leave_count += 1; return true
	d.configure(1, 2, "")
	await _common(d, "Expediciones")
	check(d.options.item_count == 3 and not d.options.is_item_disabled(0) and d.options.is_item_disabled(1) and d.options.is_item_disabled(2), "nivel y bloqueos exactos")
	for i in range(3):
		check(d.options.get_item_metadata(i) == Dungeons.list_activities()[i].id, "ID expedición")
	await _click_item(d.options, 1)
	check(d.options.get_selected_items() == PackedInt32Array([0]), "clic destino bloqueado no selecciona")
	await _click(d.button)
	check(prepare_count == 0 and d.info.text.contains("Confirmá"), "entrada requiere doble confirmación")
	await _click(d.button)
	check(prepare_count == 1 and prepared == "crypt", "entrada callback")
	d.configure(70, 3, "crypt")
	check(d.options.is_item_disabled(0) and d.options.is_item_disabled(1) and d.options.is_item_disabled(2), "en expedición bloquea otros destinos")
	await _click(d.button)
	check(leave_count == 0, "abandonar requiere confirmación")
	await _click(d.button)
	check(leave_count == 1, "abandonar callback")
	await _close(d, "Expediciones")

func _finish() -> void:
	print("SECONDARY_MENUS_SMOKE: %d/%d" % [total-failures,total])
	quit(0 if failures == 0 else 1)
