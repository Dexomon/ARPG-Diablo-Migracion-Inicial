extends CanvasLayer
signal play(id:String)
signal closed
const Link = preload("res://scripts/coop/link.gd")
const Party=preload("res://scripts/coop/campaign.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var link:=Party.new()
var rows:Dictionary
var selected:String
var start:Button
var transferred:=false
var panel := PanelContainer.new()
var options := HBoxContainer.new()
var choice := OptionButton.new()
var network := OptionButton.new()
var address := LineEdit.new()
var invite := LineEdit.new()
var ticket := LineEdit.new()
var copy_ticket: Button
var status: Label
var back: Button
func _ready() -> void:
	layer=8
	link.name="EdranParty"
	get_tree().root.add_child(link)
	link.changed.connect(_refresh)
	link.launched.connect(_launch)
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
	var title := Style.label(column,"Campaña cooperativa   ·   Prueba",Style.ACCENT,24)
	Style.Jade.plaque(title,30)
	_center(column,"2 a 4 jugadores en LAN o VPN privada de confianza   ·   "+Link.BUILD)
	_center(column,"Cada uno guarda su héroe. El anfitrión fija nivel y dificultad. Los menús no pausan.")
	for id in rows:
		var row:Dictionary=rows[id]
		if row.status!="saved":continue
		choice.add_item("%s   ·   %s   ·   Nivel %d"%[row.name,row.classId.capitalize(),row.level])
		choice.set_item_metadata(choice.item_count-1,id)
		if id==selected:choice.select(choice.item_count-1)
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
	address.placeholder_text="IPv4 o invitación completa"
	address.max_length=36
	address.text_changed.connect(_paste)
	guest.add_child(address)
	invite.placeholder_text="Código de 10 caracteres"
	invite.max_length=10
	guest.add_child(invite)
	Style.button(guest,"Conectarme",_join)
	column.add_child(ticket)
	ticket.alignment=HORIZONTAL_ALIGNMENT_CENTER
	ticket.editable=false
	ticket.hide()
	copy_ticket=Style.button(column,"Copiar invitación",_copy)
	copy_ticket.hide()
	status=_center(column,"")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	start=Style.button(column,"Entrar juntos al Refugio",link.begin)
	back=Style.button(column,"Volver a la portada   ·   Esc",_back)
	_refresh()
	if choice.item_count>0:choice.grab_focus()
	else:back.grab_focus()

func _center(parent: Control, words: String) -> Label:
	var l := Style.label(parent,words,Style.MUTED,16)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l

func _paste(value: String) -> void:
	var pair := value.strip_edges().split(" ",false)
	if pair.size()!=2 or not Link.private_ip(pair[0]) or pair[1].length()!=10: return
	address.text=pair[0]
	invite.text=pair[1]

func _host()->void:
	if not link.open(network.get_selected_metadata(),rows[choice.get_selected_metadata()],true):
		status.text="No se pudo alojar la partida. Revisá la dirección y el puerto."

func _join()->void:
	if not link.open(address.text.strip_edges(),rows[choice.get_selected_metadata()],false,invite.text.strip_edges()):
		status.text="Comprobá la dirección IPv4 privada y el código."

func _copy()->void:
	DisplayServer.clipboard_set(ticket.text)
	status.text="Invitación copiada."

func _refresh()->void:
	if transferred:return
	var online:=link.peer!=null
	var hosting:=online and link.me==1
	options.visible=not online and choice.item_count>0
	choice.disabled=online
	ticket.visible=hosting
	copy_ticket.visible=hosting
	start.visible=hosting
	start.disabled=link.heroes.size()<2
	if hosting:ticket.text=str(network.get_selected_metadata())+" "+link.code
	if online:
		var names:=PackedStringArray()
		for hero in link.heroes.values():names.append(hero.name)
		status.text="Conectando…" if names.is_empty() else "%d / 4   ·   %s\n%s"%[names.size(),"   ·   ".join(names),"El anfitrión inicia la partida. Vayan al mismo destino para compartir bajas." if names.size()>1 else "Esperando a los demás…"]
	elif choice.item_count==0:status.text="Creá un personaje en Personajes y guardalo antes de jugar en grupo."
	else:status.text=link.notice if link.notice!="" else "Usen la misma versión. Puerto UDP %d."%Link.PORT
	back.text="Abandonar sala" if online else "Volver a la portada   ·   Esc"

func _launch()->void:
	transferred=true
	hide()
	play.emit(choice.get_selected_metadata())

func _back()->void:
	if transferred:return
	if link.peer!=null:link.stop()
	else:closed.emit()

func _input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()

func _exit_tree()->void:
	if not transferred and is_instance_valid(link):link.queue_free()
