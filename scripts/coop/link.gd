extends RefCounted
## Dos equipos de confianza en una LAN o red privada virtual. No toca la API
## multijugador del árbol, ni deserializa objetos, rutas o llamadas remotas.
const Classes = preload("res://scripts/character/class_catalog.gd")
const PORT := 32151
const BUILD := "GODOT-151A.1"
const WIRE := "EDRAN-"+BUILD
const HELLO := 1
const ACCEPT := 2
const READY := 3
const INPUT := 4
const WORLD := 5
const MISMATCH := 6
const DENIED := 7
enum Phase { CLOSED, WAITING, CONNECTING, JOINING, LOADING, PLAYING }
var phase := Phase.CLOSED
var server := false
var peer: ENetMultiplayerPeer
var remote := 0
var local_class := 0
var remote_class := 0
var code := ""
var notice := ""
var controls := PackedByteArray()
var snapshot := PackedByteArray()
var _last := 0
var _reject := 0
var _quota := 0
var _since := 0

static func private_ip(ip: String) -> bool:
	if not ip.is_valid_ip_address() or ip.contains(":"): return false
	var parts := ip.split(".")
	if parts.size()!=4: return false
	for part in parts:
		if str(int(part))!=part: return false
	var a := int(parts[0])
	var b := int(parts[1])
	return ip=="127.0.0.1" or a==10 or (a==192 and b==168) or (a==172 and b>=16 and b<=31) or (a==100 and b>=64 and b<=127)

func host(ip: String, cls: int, port: int = PORT) -> bool:
	if phase!=Phase.CLOSED or not private_ip(ip) or cls<0 or cls>=Classes.IDS.size(): return false
	peer=ENetMultiplayerPeer.new()
	peer.set_bind_ip(ip)
	peer.peer_connected.connect(_connected)
	peer.peer_disconnected.connect(_disconnected)
	if peer.create_server(port,1)!=OK:
		stop("No se pudo alojar. Revisá la dirección y si el puerto está ocupado.")
		return false
	server=true
	local_class=cls
	code=Crypto.new().generate_random_bytes(5).hex_encode()
	phase=Phase.WAITING
	notice="Esperando a tu compañero…"
	return true

func join(ip: String, invite: String, cls: int, port: int = PORT) -> bool:
	if phase!=Phase.CLOSED or cls<0 or cls>=Classes.IDS.size(): return false
	if not private_ip(ip) or invite.length()!=10 or not invite.is_valid_hex_number(false) or invite.begins_with("+") or invite.begins_with("-"):
		notice="Ingresá la IPv4 privada del anfitrión y las 10 caracteres del código."
		return false
	server=false
	local_class=cls
	peer=ENetMultiplayerPeer.new()
	if peer.create_client(ip,port)!=OK:
		stop("No se pudo iniciar la conexión.")
		return false
	code=invite.to_lower()
	phase=Phase.CONNECTING
	_last=Time.get_ticks_msec()
	notice="Conectando…"
	return true

func stop(message: String = "") -> void:
	if peer!=null: peer.close()
	peer=null
	phase=Phase.CLOSED
	remote=0
	_reject=0
	_quota=0
	_since=0
	code=""
	controls=PackedByteArray()
	snapshot=PackedByteArray()
	notice=message

func _send(data: PackedByteArray, reliable: bool = true) -> void:
	if peer==null or remote==0 or peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
	peer.set_target_peer(remote)
	peer.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	peer.put_packet(data)

func _greeting(kind: int) -> PackedByteArray:
	var packet := PackedByteArray([kind,local_class])
	packet.append_array(WIRE.to_ascii_buffer())
	if kind==HELLO: packet.append_array(code.to_ascii_buffer())
	return packet

func _refuse(reason: int, now: int) -> void:
	_send(PackedByteArray([reason]))
	_reject=now+350

func _receive(data: PackedByteArray, now: int) -> void:
	if data.is_empty() or data.size()>192 or _reject>0: return
	var kind := data[0]
	if phase==Phase.JOINING:
		if not server and kind in [DENIED,MISMATCH]:
			stop("Código incorrecto. Pedí una invitación nueva." if kind==DENIED else "Versiones incompatibles. Actualicen ambos juegos.")
			return
		if kind!=(HELLO if server else ACCEPT) or data.size()<2 or data[1]>=Classes.IDS.size(): return
		if data.size()!=2+WIRE.length()+(10 if server else 0) or data.slice(2,2+WIRE.length())!=WIRE.to_ascii_buffer():
			if server: _refuse(MISMATCH,now)
			else: stop("Versiones incompatibles. Actualicen ambos juegos.")
			return
		if server:
			if data.slice(2+WIRE.length())!=code.to_ascii_buffer():
				_refuse(DENIED,now)
				return
			_send(_greeting(ACCEPT))
		remote_class=data[1]
		code=""
		phase=Phase.LOADING
		_last=now
		notice="Preparando el campo de entrenamiento…"
	elif server and phase==Phase.LOADING and kind==READY and data.size()==1:
		phase=Phase.PLAYING
		_last=now
	elif phase==Phase.PLAYING:
		if server and kind==INPUT and data.size()==6 and data[5]<64:
			# Conservar pulsaciones de un solo cuadro entre dos ticks de física.
			if controls.size()==6: data[5]|=controls[5]&60
			controls=data
			_last=now
		elif not server and kind==WORLD and data.size()>=4:
			snapshot=data
			_last=now

func loaded() -> void:
	if not server and phase==Phase.LOADING:
		_send(PackedByteArray([READY]))
		phase=Phase.PLAYING

func transmit(data: PackedByteArray) -> void:
	if phase==Phase.PLAYING and data.size()>=(4 if server else 6) and data[0]==(WORLD if server else INPUT):
		_send(data,not server and (data[5]&60)!=0)

func _connected(id: int) -> void:
	if phase!=Phase.WAITING or id<=1: return
	remote=id
	phase=Phase.JOINING
	_last=Time.get_ticks_msec()

func _disconnected(id: int) -> void:
	if remote==id: remote=0

func poll() -> void:
	if peer==null: return
	var now := Time.get_ticks_msec()
	peer.poll()
	if server and phase!=Phase.WAITING and remote==0:
		stop("Tu compañero se desconectó. Podés crear otra sala.")
		return
	var status := peer.get_connection_status()
	if status==MultiplayerPeer.CONNECTION_DISCONNECTED:
		stop("Se cerró la conexión. Podés iniciar otra sala.")
		return
	if phase==Phase.CONNECTING and status==MultiplayerPeer.CONNECTION_CONNECTED:
		remote=1
		phase=Phase.JOINING
		_last=now
		_send(_greeting(HELLO))
	if now-_since>=1000:
		_quota=0
		_since=now
	while peer!=null and peer.get_available_packet_count()>0:
		_quota+=1
		if _quota>180:
			stop("Se interrumpió la sala por exceso de mensajes.")
			return
		var sender := peer.get_packet_peer()
		var packet := peer.get_packet()
		if sender==remote: _receive(packet,now)
	if peer==null or phase==Phase.WAITING: return
	if _reject>0 and now>=_reject:
		stop("Invitación rechazada. Creá otra sala.")
	elif now-_last>(20000 if phase==Phase.LOADING else 10000):
		stop("Se agotó la espera. Revisá la red privada, el código y la versión.")
	elif server and phase==Phase.PLAYING and now-_last>300:
		controls=PackedByteArray()
