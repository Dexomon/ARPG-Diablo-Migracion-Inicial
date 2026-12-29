extends SceneTree
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Pause = preload("res://scripts/ui/pause_menu.gd")
const Sheet = preload("res://scripts/ui/character_sheet.gd")
const Talk = preload("res://scripts/roadside_c/dialogue.gd")
const Arrival = preload("res://scripts/ui/obsidian/arrival.gd")
var checks := 0
var failed := 0

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(detail)

func _initialize() -> void:
	run.call_deferred()

func settle() -> void:
	for i in 4: await process_frame

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var pause := Pause.new()
	var sheet := Sheet.new()
	var talk := Talk.new()
	var other := Talk.new()
	root.add_child(other)
	var arrival := Arrival.new()
	for view in [pause,sheet,talk,arrival]:
		root.add_child(view)
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size = dims
		var bounds := Rect2(Vector2.ZERO,Vector2(dims))
		arrival.show()
		await settle()
		check(arrival.get_global_rect()==bounds,"Carga a pantalla completa")
		for line in arrival.get_child(0).get_children():
			check(bounds.encloses(line.get_global_rect()),"Texto de carga visible")
		arrival.hide()
		pause.toggle()
		await settle()
		check(pause._heading.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER,"Cabecera de pausa")
		check(pause._heading.get_child(0).mouse_filter==Control.MOUSE_FILTER_IGNORE,"La insignia no intercepta pulsaciones")
		check(pause._resume.has_focus() and bounds.encloses(pause._resume.get_global_rect()),"Continuar accesible")
		check(pause._settings_button.get_theme_stylebox("normal") is StyleBoxTexture,"Botón ornamentado")
		pause._settings_button.pressed.emit()
		await settle()
		check(pause._options.visible and pause._options._volume.has_focus(),"Entrada de opciones")
		check(pause._options._general_tab.button_pressed,"Selección de pestaña")
		check(bounds.encloses(pause._dismiss.get_global_rect()),"Volver visible")
		check(pause.back_to_pause() and pause._settings_button.has_focus(),"Volver conserva el foco")
		pause.toggle()
		sheet.toggle()
		await settle()
		check(bounds.encloses(sheet.close_button.get_global_rect()),"Salida de ficha")
		check(sheet.cards.size()==4 and sheet.values.size()==21,"Resumen y valores de la ficha")
		sheet.toggle()
		talk.configure({"speaker":"Viajera","title":"El paso","phase":"done","text":"Un camino largo. ".repeat(50)})
		talk.toggle()
		await settle()
		var close := talk.panel.find_child("Dismiss",true,false) as Button
		check(bounds.encloses(talk.panel.get_global_rect()),"Diálogo dentro de la ventana")
		check(other.panel.get_global_rect()==talk.panel.get_global_rect(),"Dos ventanas independientes")
		check(talk.panel.size.x<=940 and talk.panel.position.y>0,"Encuadre inferior")
		check(bounds.encloses(close.get_global_rect()),"Salir incluso con diálogo largo")
		close.pressed.emit()
		check(not talk.panel.visible,"Cerrar la charla")
	for view in [pause,sheet,talk,arrival,other]: view.free()
	root.size = Vector2i(960,540)
	await settle()
	print("149A menús ",checks-failed,"/",checks)
	quit(int(failed>0))
