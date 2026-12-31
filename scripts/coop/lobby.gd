extends VBoxContainer
## A page of the pause menu. Never creates a character or restarts a scene.
const Party=preload("res://scripts/coop/visit.gd")
const Link=preload("res://scripts/coop/link.gd")
const Style=preload("res://scripts/ui/obsidian/menu.gd")
var world
var link:Party
var port:=Link.PORT
var options:=GridContainer.new()
var network:=OptionButton.new()
var address:=LineEdit.new()
var invite:=LineEdit.new()
var ticket:=LineEdit.new()
var status:Label
var copy_ticket:Button
var leave:Button
var back:Button
var summary:Label
var host_button:Button
var join_button:Button

func _ready()->void:
	add_theme_constant_override("separation",10)
	summary=_center(self,"")
	_center(self,"Hasta cuatro jugadores en LAN o VPN privada de confianza  ·  "+Link.BUILD)
	_center(self,"Cada uno guarda su héroe. Las misiones y el mapa son del anfitrión. En grupo el mundo sigue activo.")
	add_child(options)
	options.columns=2
	options.resized.connect(func():options.columns=2 if options.size.x>=810 else 1)
	options.add_theme_constant_override("separation",12)
	var host:=Style.section(options,"Mi mundo")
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
	Style.label(host,"Elegí tu IPv4 y compartí la invitación en privado.",Style.MUTED,15)
	host_button=Style.button(host,"Abrir a amigos",_host)
	Style.Jade.action(host_button)
	var guest:=Style.section(options,"Visitar a un amigo")
	address.placeholder_text="IPv4 o invitación completa"
	address.max_length=36
	address.text_changed.connect(_paste)
	guest.add_child(address)
	invite.placeholder_text="Código de 10 caracteres"
	invite.max_length=10
	guest.add_child(invite)
	join_button=Style.button(guest,"Unirme con mi personaje",_join)
	add_child(ticket)
	ticket.alignment=HORIZONTAL_ALIGNMENT_CENTER
	ticket.editable=false
	copy_ticket=Style.button(self,"Copiar invitación",_copy)
	status=_center(self,"")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	leave=Style.button(self,"",_leave)
	back=Style.button(self,"Volver  ·  Esc",func():world.pause_menu.back_to_pause())
	visibility_changed.connect(func():
		if not is_visible_in_tree():cancel())

func _center(parent: Control, words: String) -> Label:
	var l := Style.label(parent,words,Style.MUTED,16)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l

func _paste(value: String) -> void:
	var pair := value.strip_edges().split(" ",false)
	if pair.size()!=2 or not Link.private_ip(pair[0]) or pair[1].length()!=10: return
	address.text=pair[0]
	invite.text=pair[1]

func _start()->bool:
	if world.party!=null or not world._can_visit() or not is_visible_in_tree():return false
	if not world.save_character():
		status.text="No se pudo guardar tu personaje. Seguís en tu mundo."
		return false
	cancel()
	link=Party.new()
	get_tree().root.add_child(link)
	link.changed.connect(refresh)
	return true

func _host()->void:
	if not _start():return
	if not link.host_world(world,network.get_selected_metadata(),port):
		cancel()
		status.text="No se pudo abrir tu mundo. Revisá la dirección y el puerto."
	else:refresh()

func _join()->void:
	if not _start():return
	if not link.visit_world(world,address.text.strip_edges(),invite.text.strip_edges(),port):
		cancel()
		status.text="Comprobá la dirección IPv4 privada y el código."
	else:refresh()

func _copy()->void:
	DisplayServer.clipboard_set(ticket.text)
	status.text="Invitación copiada."

func refresh()->void:
	if not is_inside_tree() or not is_visible_in_tree():return
	var online:=is_instance_valid(link) and link.peer!=null
	var hosting:=online and link.me==1
	summary.text="%s  ·  Nivel %d  ·  %s"%[world.display_name,world.inventory.level,world.Classes.definition(world.selected_class).name]
	options.visible=not online
	ticket.visible=hosting
	copy_ticket.visible=hosting
	leave.visible=online
	if not hosting:ticket.text=""
	if hosting:ticket.text=link._address+" "+link.code
	if online:
		var names:=PackedStringArray()
		for hero in link.heroes.values():names.append(hero.name)
		status.text="Conectando…" if names.is_empty() else "%d / 4   ·   %s"%[names.size(),"   ·   ".join(names)]
		if link.started and not hosting:status.text+="\nEl anfitrión dirige las conversaciones de campaña. Las bajas en la misma zona cuentan para el grupo."
		leave.text="Cerrar a amigos y seguir solo" if hosting else ("Volver a mi refugio" if link.started else "Cancelar conexión")
	else:
		status.text=link.notice if is_instance_valid(link) and not link.notice.is_empty() else "Misma versión  ·  UDP %d  ·  Al salir de una visita volvés a tu refugio."%port

func _leave()->void:
	if not is_instance_valid(link):return
	if link==world.party:
		if not world.save_character():
			status.text="No se pudo guardar tu personaje."
			return
		link.finish()
	else:cancel()
	refresh()

func cancel()->void:
	if is_instance_valid(link) and link!=world.party:
		link.stop()
		link.queue_free()
		link=null

func _exit_tree()->void:
	cancel()
