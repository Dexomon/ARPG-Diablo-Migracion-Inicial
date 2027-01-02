extends RefCounted
## Dos equipos de confianza en una LAN o red privada virtual. No toca la API
## multijugador del árbol, ni deserializa objetos, rutas o llamadas remotas.
const Classes = preload("res://scripts/character/class_catalog.gd")
const PORT := 32151
const BUILD := "GODOT-160A.1"
const WIRE := "EDRAN-"+BUILD
const HELLO := 1
const ACCEPT := 2
const READY := 3
const INPUT := 4
const WORLD := 5
const MISMATCH := 6
const DENIED := 7
const RESUME := 8
const LEAVE := 9
const HOLD := 10
const GRACE_MS := 25000
const SILENCE_MS := 1000
enum Phase { CLOSED,WAITING,CONNECTING,JOINING,LOADING,PLAYING,RETRY }
var attempt := 0
var _ip := ""
var _port := PORT
var _key := PackedByteArray()
var _until := 0
var _retry_at := 0
var _holding := false
var _sequence := 0
var _received := -1
var _edge := -1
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

static func valid_invite(value:String)->bool:
	return value.length()==10 and not value.begins_with("+") and not value.begins_with("-") and value.is_valid_hex_number(false)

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
	_ip=ip
	_port=port
	local_class=cls
	code=Crypto.new().generate_random_bytes(5).hex_encode()
	phase=Phase.WAITING
	notice="Esperando a tu compañero…"
	return true

func join(ip: String, invite: String, cls: int, port: int = PORT) -> bool:
	if phase!=Phase.CLOSED or cls<0 or cls>=Classes.IDS.size(): return false
	if not private_ip(ip) or not valid_invite(invite):
		notice="Ingresá la IPv4 privada del anfitrión y los 10 caracteres del código."
		return false
	server=false
	_ip=ip
	_port=port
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

func leave() -> void:
	if phase==Phase.PLAYING and peer!=null and remote!=0:
		_send(PackedByteArray([LEAVE]))
		if peer.host!=null: peer.host.flush()
		# Dar al receptor un ciclo para leer LEAVE antes de cortar el socket.
		var tree := Engine.get_main_loop() as SceneTree
		if tree!=null:
			tree.create_timer(.25).timeout.connect(_close_later.bind(peer))
			peer=null
	stop()

static func _close_later(previous: ENetMultiplayerPeer) -> void:
	previous.close()

func _drop_transport() -> void:
	if peer!=null: peer.close()
	peer=null
	remote=0
	_holding=false
	_reject=0
	_quota=0
	_received=-1
	_edge=-1
	_sequence=0
	controls=PackedByteArray()
	snapshot=PackedByteArray()

func stop(message: String = "") -> void:
	_drop_transport()
	_key=PackedByteArray()
	_ip=""
	_until=0
	_retry_at=0
	attempt=0
	phase=Phase.CLOSED
	_since=0
	code=""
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
	else: packet.append_array(_key)
	return packet

func _refuse(reason: int, now: int) -> void:
	_send(PackedByteArray([reason]))
	_reject=now+350

func recovering() -> bool:
	return _until>0

func seconds_left() -> int:
	return maxi(0,ceili((_until-Time.get_ticks_msec())/1000.0))

func silent() -> bool:
	return phase==Phase.PLAYING and Time.get_ticks_msec()-_last>=SILENCE_MS

func paused() -> bool:
	return recovering() or silent() or _holding

# Se conserva la simulación, nunca el socket ni las órdenes de la sesión caída.
# La clave de retorno permanece solo en la memoria de esta pareja.
func _retry(now: int) -> void:
	if _key.size()!=16:
		stop("Se cerró la conexión. Podés iniciar otra sala.")
		return
	_drop_transport()
	if _until==0: _until=now+GRACE_MS
	phase=Phase.RETRY
	_retry_at=now+(100 if server else 650)

func _reopen(now: int) -> void:
	peer=ENetMultiplayerPeer.new()
	_last=now
	if server:
		peer.set_bind_ip(_ip)
		peer.peer_connected.connect(_connected)
		peer.peer_disconnected.connect(_disconnected)
		if peer.create_server(_port,1)==OK:
			phase=Phase.WAITING
			return
	elif peer.create_client(_ip,_port)==OK:
		phase=Phase.CONNECTING
		return
	_retry(now)

func _handshake(data: PackedByteArray, now: int) -> void:
	var kind := data[0]
	if not server and kind in [DENIED,MISMATCH]:
		if recovering(): _retry(now)
		else: stop("Código incorrecto. Pedí una invitación nueva." if kind==DENIED else "Versiones incompatibles. Actualicen ambos juegos.")
		return
	var expected := RESUME if recovering() else HELLO
	if server and kind!=expected:
		_refuse(DENIED,now)
		return
	if not server and kind!=ACCEPT: return
	if data.size()<2 or data[1]>=Classes.IDS.size(): return
	var offset := 2+WIRE.length()
	if data.size()!=offset+(10 if kind==HELLO else 16) or data.slice(2,offset)!=WIRE.to_ascii_buffer():
		if server: _refuse(MISMATCH,now)
		else: stop("Versiones incompatibles. Actualicen ambos juegos.")
		return
	var proof := data.slice(offset)
	if recovering() and (proof!=_key or data[1]!=remote_class):
		if server: _refuse(DENIED,now)
		else: _retry(now)
		return
	if server:
		if kind==HELLO:
			if proof!=code.to_ascii_buffer():
				_refuse(DENIED,now)
				return
			_key=Crypto.new().generate_random_bytes(16)
		_send(_greeting(ACCEPT))
	else: _key=proof
	remote_class=data[1]
	code=""
	phase=Phase.LOADING
	_last=now
	notice="Preparando el campo de entrenamiento…"

# Un paquete fiable de habilidad puede llegar después del de movimiento.
# Conservamos sólo la pulsación reciente, sin volver a una dirección vieja.
func _input_frame(data: PackedByteArray, now: int) -> void:
	if data.size()!=9 or data[5]>=128 or data[8]!=attempt: return
	var seq := data.decode_u16(6)
	var gap := (seq-_received)&65535
	var newer := _received<0 or (gap>0 and gap<32768)
	var edge_gap := (seq-_edge)&65535
	var fresh_edge := _edge<0 or (edge_gap>0 and edge_gap<32768)
	var edges := data[5]&60
	if not newer:
		if edges!=0 and fresh_edge and ((_received-seq)&65535)<=12 and controls.size()==6:
			controls[5]|=edges
			_edge=seq
		return
	_received=seq
	var cmd := data.slice(0,6)
	if edges!=0: _edge=seq
	if controls.size()==6: cmd[5]|=controls[5]&60
	controls=cmd
	_holding=false
	_last=now

func _receive(data: PackedByteArray, now: int) -> void:
	if data.is_empty() or data.size()>192 or _reject>0: return
	var kind := data[0]
	if phase==Phase.JOINING:
		_handshake(data,now)
	elif server and phase==Phase.LOADING and kind==READY and data.size()==1:
		phase=Phase.PLAYING
		_until=0
		_last=now
	elif phase==Phase.PLAYING:
		if kind==LEAVE and data.size()==1:
			stop("Tu compañero salió de la sala.")
		elif server and kind==INPUT: _input_frame(data,now)
		elif server and kind==HOLD and data.size()==1:
			_holding=true
			controls=PackedByteArray()
			_last=now
		elif not server and kind==WORLD and data.size()>=4:
			snapshot=data
			_last=now

func loaded() -> void:
	if not server and phase==Phase.LOADING:
		_send(PackedByteArray([READY]))
		phase=Phase.PLAYING
		_last=Time.get_ticks_msec()
		_until=0

func transmit(data: PackedByteArray) -> void:
	if phase!=Phase.PLAYING: return
	if server:
		if data.size()>=4 and data[0]==WORLD: _send(data,false)
	elif silent(): _send(PackedByteArray([HOLD]),false)
	elif data.size()==6 and data[0]==INPUT:
		var packet := data.duplicate()
		packet.resize(9)
		packet.encode_u16(6,_sequence)
		packet[8]=attempt
		_sequence=(_sequence+1)&65535
		_send(packet,(data[5]&60)!=0)

func _connected(id: int) -> void:
	if phase!=Phase.WAITING or id<=1: return
	remote=id
	phase=Phase.JOINING
	_last=Time.get_ticks_msec()

func _disconnected(id: int) -> void:
	if remote==id: remote=0

func poll() -> void:
	var now := Time.get_ticks_msec()
	if recovering() and now>=_until:
		stop("No se recuperó la conexión. Creá una sala nueva.")
		return
	if phase==Phase.RETRY and now>=_retry_at: _reopen(now)
	if peer==null: return
	if peer.get_connection_status()!=MultiplayerPeer.CONNECTION_DISCONNECTED: peer.poll()
	if server and phase!=Phase.WAITING and remote==0:
		if recovering() or phase==Phase.PLAYING: _retry(now)
		else: stop("Tu compañero se desconectó. Podés crear otra sala.")
		return
	var status := peer.get_connection_status()
	if status==MultiplayerPeer.CONNECTION_DISCONNECTED:
		if recovering() or phase==Phase.PLAYING: _retry(now)
		else: stop("Se cerró la conexión. Podés iniciar otra sala.")
		return
	if phase==Phase.CONNECTING and status==MultiplayerPeer.CONNECTION_CONNECTED:
		remote=1
		phase=Phase.JOINING
		_last=now
		_send(_greeting(RESUME if recovering() else HELLO))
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
		if recovering(): _retry(now)
		else: stop("Invitación rechazada. Creá otra sala.")
	elif (recovering() or phase==Phase.PLAYING) and now-_last>3200:
		_retry(now)
	elif now-_last>(20000 if phase==Phase.LOADING else 10000):
		stop("Se agotó la espera. Revisá la red privada, el código y la versión.")
	elif server and phase==Phase.PLAYING and now-_last>300:
		controls=PackedByteArray()
