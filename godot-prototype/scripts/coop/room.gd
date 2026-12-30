extends CanvasLayer
## Una sala vive únicamente mientras la portada la tiene abierta.
signal closed
const Link = preload("res://scripts/coop/link.gd")
const Battle = preload("res://scripts/coop/battle.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var link := Link.new()
var match_view: Battle
var panel := PanelContainer.new()
var options := HBoxContainer.new()
var choice := OptionButton.new()
var network := OptionButton.new()
var address := LineEdit.new()
var invite := LineEdit.new()
var ticket := LineEdit.new()
var status: Label
var back: Button
var top := Label.new()
var bottom := Label.new()
var _tick := 0

func _ready() -> void:
	layer=8
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left=-430
	panel.offset_right=430
	panel.offset_top=-240
	panel.offset_bottom=240
	panel.theme=Style.Jade.theme(true)
	Style.Jade.mount(panel,16,true)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	panel.add_child(column)
	var title := Style.label(column,"Cooperativo   ·   Beta",Style.ACCENT,24)
	Style.Jade.plaque(title,30)
	_center(column,"Dos jugadores en LAN o VPN privada de confianza   ·   "+Link.BUILD)
	_center(column,"Tres oleadas con héroes temporales. Sin botín ni cambios en tus partidas.")
	for cls in Link.Classes.IDS: choice.add_item("Clase   ·   "+cls.capitalize())
	column.add_child(choice)
	column.add_child(options)
	options.add_theme_constant_override("separation",12)
	var host := Style.section(options,"Crear partida")
	var ips := PackedStringArray()
	for ip in IP.get_local_addresses():
		if Link.private_ip(ip) and ip!="127.0.0.1" and not ips.has(ip):
			if ip.begins_with("100."): ips.insert(0,ip)
			else: ips.append(ip)
	ips.append("127.0.0.1")
	for ip in ips:
		network.add_item(ip+("   ·   Solo esta PC" if ip=="127.0.0.1" else ""))
		network.set_item_metadata(network.item_count-1,ip)
	host.add_child(network)
	Style.label(host,"Elegí tu IPv4 y compartí el código en privado.",Style.MUTED,15)
	Style.Jade.action(Style.button(host,"Alojar partida",_host))
	var guest := Style.section(options,"Unirse a una partida")
	address.placeholder_text="IPv4 del anfitrión"
	address.max_length=15
	guest.add_child(address)
	invite.placeholder_text="Código de 10 caracteres"
	invite.max_length=10
	guest.add_child(invite)
	Style.button(guest,"Conectarme",_join)
	column.add_child(ticket)
	ticket.alignment=HORIZONTAL_ALIGNMENT_CENTER
	ticket.editable=false
	ticket.hide()
	status=_center(column,"Ambos necesitan la misma versión. Puerto UDP %d."%Link.PORT)
	back=Style.button(column,"Volver a la portada   ·   Esc",_back)
	choice.grab_focus()
	for line in [top,bottom]:
		add_child(line)
		line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		line.mouse_filter=Control.MOUSE_FILTER_IGNORE
		line.add_theme_stylebox_override("normal",Style.box(Style.BACK,Style.BORDER,8))
		line.add_theme_color_override("font_color",Style.ACCENT)
		line.add_theme_font_size_override("font_size",16)
		line.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP if line==top else Control.PRESET_CENTER_BOTTOM)
		line.grow_horizontal=Control.GROW_DIRECTION_BOTH
		line.grow_vertical=Control.GROW_DIRECTION_END if line==top else Control.GROW_DIRECTION_BEGIN
		line.hide()

func _center(parent: Control, words: String) -> Label:
	var l := Style.label(parent,words,Style.MUTED,16)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l

func _host() -> void:
	var ip: String=network.get_selected_metadata()
	if link.host(ip,choice.selected):
		ticket.text="IPv4   %s      ·      Código   %s"%[ip,link.code]
		ticket.show()
	_refresh()

func _join() -> void:
	if link.join(address.text.strip_edges(),invite.text.strip_edges(),choice.selected):
		invite.clear()
	_refresh()

func _refresh() -> void:
	var idle := link.phase==Link.Phase.CLOSED
	if is_instance_valid(match_view):
		match_view.queue_free()
		match_view=null
	panel.show()
	top.hide()
	bottom.hide()
	options.visible=idle
	choice.visible=idle
	if idle:
		ticket.clear()
		ticket.hide()
	back.text="Volver a la portada   ·   Esc" if idle else "Cancelar   ·   Esc"
	Style.set_feedback(status,link.notice,false,idle and not link.notice.is_empty())
	if idle: choice.grab_focus()
	else: back.grab_focus()

func _back() -> void:
	if link.phase==Link.Phase.CLOSED:
		closed.emit()
	else:
		link.stop()
		_refresh()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()

func _exit_tree() -> void:
	link.stop()

func _start() -> void:
	ticket.clear()
	panel.hide()
	match_view=Battle.new()
	add_child(match_view)
	var first := link.local_class if link.server else link.remote_class
	var second := link.remote_class if link.server else link.local_class
	match_view.start(link.server,first,second)
	link.loaded()
	top.show()
	bottom.show()
	top.text="Esperando al otro jugador…"
	bottom.text="Esc   ·   Salir de la sala"

func _physics_process(delta: float) -> void:
	if link.phase==Link.Phase.CLOSED: return
	link.poll()
	if link.phase==Link.Phase.CLOSED:
		_refresh()
		return
	if not is_instance_valid(match_view) and link.phase in [Link.Phase.LOADING,Link.Phase.PLAYING]: _start()
	if link.phase!=Link.Phase.PLAYING: return
	var b := match_view
	var cmd := b.heroes[b.local].sample(b.court.camera)
	_tick+=1
	if link.server:
		b.step_host(delta,cmd,link.controls)
		if link.controls.size()==6: link.controls[5]&=3
		if _tick%3==0: link.transmit(b.world())
	else:
		link.transmit(cmd)
		if not link.snapshot.is_empty():
			if not b.receive(link.snapshot):
				link.stop("Estado de partida incompatible. Usen el mismo paquete.")
				_refresh()
				return
			link.snapshot=PackedByteArray()
		b.step_guest(delta)
	if _tick%3==0: _hud(b)

func _hud(b: Battle) -> void:
	var me := b.heroes[b.local]
	var ally := b.heroes[1-b.local]
	var heading := "Oleada %d / %d"%[b.wave+1,Battle.WAVES.size()]
	if b.result!=Battle.Result.ACTIVE:
		heading="Victoria" if b.result==Battle.Result.VICTORY else "Derrota"
		heading+="   ·   R para repetir" if link.server else "   ·   El anfitrión puede reiniciar"
	elif not me.health.alive(): heading+="   ·   Caíste"
	top.text="Tu vida %d    •    %s    •    Vida del aliado %d"%[me.health.current,heading,ally.health.current]
	var skills := PackedStringArray()
	for i in 2:
		var id: String=me.skill_ids[i]
		var left := ceili(me.abilities.remaining(id))
		skills.append("%d  %s%s"%[i+1,me.SkillCatalog.get_skill(id).name," (%ds)"%left if left>0 else ""])
	bottom.text="    ".join(skills)+"    •    Recurso %d    •    Q  Poción%s"%[int(me.abilities.resource)," (%ds)"%ceili(me.potion_cooldown) if me.potion_cooldown>0 else ""]
	bottom.text+="\nWASD   Mover   ·   Shift   Correr   ·   Espacio   Esquivar   ·   Clic o F   Atacar   ·   Esc   Salir"
