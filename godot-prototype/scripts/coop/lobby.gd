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
var reveal:=CheckButton.new()
var capacity_label:Label
var _next_update:=0

func _ready()->void:
	add_theme_constant_override("separation",10)
	summary=_center(self,"")
	_center(self,"Hasta cuatro jugadores en LAN o VPN privada de confianza  ·  "+Link.BUILD)
	_center(self,"Cada uno guarda su héroe. Las misiones y el mapa son del anfitrión. En grupo el mundo sigue activo.")
	add_child(options)
	options.columns=2
	options.resized.connect(func():options.columns=2 if options.size.x>=810 else 1)
	options.add_theme_constant_override("h_separation",12)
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
	network.item_selected.connect(func(_index:int):_address_hint())
	host.add_child(network)
	Style.label(host,"Elegí tu IPv4 y compartí la invitación en privado.",Style.MUTED,15)
	host_button=Style.button(host,"Abrir a amigos",_host)
	Style.Jade.action(host_button)
	var guest:=Style.section(options,"Visitar a un amigo")
	address.placeholder_text="IPv4 o invitación completa"
	address.max_length=64
	address.text_changed.connect(_paste)
	guest.add_child(address)
	invite.placeholder_text="Código de 10 caracteres"
	invite.max_length=32
	invite.secret=true
	invite.text_submitted.connect(func(_value:String):_join())
	guest.add_child(invite)
	join_button=Style.button(guest,"Unirme con mi personaje",_join)
	var share:=HBoxContainer.new()
	add_child(share)
	share.add_child(ticket)
	ticket.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	ticket.secret=true
	reveal.text="Mostrar invitación"
	reveal.toggled.connect(func(showing:bool):ticket.secret=not showing)
	share.add_child(reveal)
	ticket.alignment=HORIZONTAL_ALIGNMENT_CENTER
	ticket.editable=false
	copy_ticket=Style.button(self,"Copiar invitación",_copy)
	capacity_label=_center(self,"")
	capacity_label.add_theme_color_override("font_color",Style.ACCENT)
	status=_center(self,"")
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	leave=Style.button(self,"",_leave)
	back=Style.button(self,"Volver  ·  Esc",func():world.pause_menu.back_to_pause())
	visibility_changed.connect(func():
		if not is_visible_in_tree():
			reveal.button_pressed=false
			invite.clear()
			set_process(false)
			cancel())
	set_process(false)

func _center(parent: Control, words: String) -> Label:
	var l := Style.label(parent,words,Style.MUTED,16)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l

func _paste(value: String) -> void:
	var pair := value.strip_edges().replace("\t"," ").replace("\n"," ").replace("\r"," ").split(" ",false)
	if pair.size()!=2 or not Link.private_ip(pair[0]) or not Link.valid_invite(pair[1]): return
	address.text=pair[0]
	invite.text=pair[1].to_upper()

func focus_first()->void:
	if not is_visible_in_tree():return
	if options.visible:network.grab_focus()
	elif copy_ticket.visible:copy_ticket.grab_focus()
	else:back.grab_focus()

func _address_hint()->void:
	if network.get_selected_metadata()=="127.0.0.1":
		status.text="Solo esta PC. Para jugar entre equipos, elegí la IPv4 de tu LAN o VPN privada."
	else:
		status.text="Usen la misma versión y red privada · UDP %d."%port

func _start()->bool:
	if not is_visible_in_tree() or world.party!=null or (is_instance_valid(link) and link.peer!=null):return false
	if not world._can_visit():
		status.text="Para usar Amigos, volvé al refugio o al campo con un personaje activo."
		return false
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
		status.text="No se pudo abrir tu mundo. Revisá la IPv4 y si otra partida usa UDP %d."%port
	else:refresh()

func _join()->void:
	if not options.is_visible_in_tree():return
	if not Link.private_ip(address.text.strip_edges()):
		status.text="Pegá la invitación completa o escribí la IPv4 privada del anfitrión."
		address.grab_focus()
		address.select_all()
		return
	if not Link.valid_invite(invite.text.strip_edges()):
		status.text="El código tiene 10 caracteres del 0 al 9 y de la A a la F."
		invite.grab_focus()
		invite.select_all()
		return
	if not _start():return
	if not link.visit_world(world,address.text.strip_edges(),invite.text.strip_edges(),port):
		cancel()
		status.text="Comprobá la dirección IPv4 privada y el código."
	else:refresh()

func _copy()->void:
	if not copy_ticket.is_visible_in_tree() or ticket.text.is_empty():return
	DisplayServer.clipboard_set(ticket.text)
	status.text="Invitación copiada."

func _process(_delta:float)->void:
	if Time.get_ticks_msec()>=_next_update:_show_capacity()

func _show_capacity()->void:
	set_process(false)
	capacity_label.hide()
	if not is_visible_in_tree() or not is_instance_valid(link) or link.peer==null or link.me!=1:return
	var room:=link.capacity()
	var hint:="Plazas libres · %d"%room.free
	if room.reserved>0:
		hint+="    Reservadas · %d    Primera liberación en %d s"%[room.reserved,room.seconds]
		_next_update=Time.get_ticks_msec()+500
		set_process(true)
	elif room.free==0:hint="Sala llena · 4 jugadores"
	if link._address=="127.0.0.1":hint+="    Solo esta PC"
	capacity_label.text=hint
	capacity_label.show()

func refresh()->void:
	var online:=is_instance_valid(link) and link.peer!=null
	var hosting:=online and link.me==1
	# Closing the panel does not end a hosted world. Clear its invitation
	# on disconnect even if the panel is already out of view.
	if not hosting:ticket.clear()
	if not is_inside_tree() or not is_visible_in_tree():return
	summary.text="%s  ·  Nivel %d  ·  %s"%[world.display_name,world.inventory.level,world.Classes.definition(world.selected_class).name]
	var changing_page:=options.visible!=(not online)
	options.visible=not online
	ticket.visible=hosting
	ticket.get_parent().visible=hosting
	if not hosting:reveal.button_pressed=false
	_show_capacity()
	copy_ticket.visible=hosting
	leave.visible=online
	if hosting:ticket.text=link._address+" "+link.code
	if online:
		var names:=PackedStringArray()
		for hero in link.heroes.values():names.append(hero.name)
		status.text="Conectando…" if names.is_empty() else "%d / 4   ·   %s"%[names.size(),"   ·   ".join(names)]
		if link.started and not hosting:status.text+="\nEl anfitrión dirige las conversaciones de campaña. Las bajas en la misma zona cuentan para el grupo."
		leave.text="Cerrar a amigos y seguir solo" if hosting else ("Volver a mi refugio" if link.started else "Cancelar conexión")
	else:
		if is_instance_valid(link) and not link.notice.is_empty():status.text=link.notice
		else:_address_hint()
	if changing_page:
		if online:
			if hosting:copy_ticket.grab_focus()
			else:leave.grab_focus()
		elif is_instance_valid(link) and not link.notice.is_empty():
			invite.grab_focus()
			invite.select_all()
		else:network.grab_focus()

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
