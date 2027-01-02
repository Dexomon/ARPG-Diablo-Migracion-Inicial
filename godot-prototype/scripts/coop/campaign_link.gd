extends Node
## Private ENet session. The host assigns identity and elects one simulation
## per area. No engine RPCs, object decoding, filesystem paths or save data.
signal launched
signal changed
signal received(sender:int, event:Array)
const Link = preload("res://scripts/coop/link.gd")
const Look = preload("res://scripts/character/appearance.gd")
const LIMIT := 4
const MAX_PACKET_BYTES := 8192
const MAX_PACKETS_PER_SECOND := 512
const HISTORY_ROWS := 32
const GRACE_MS := 25000
const SILENCE_MS := 6000
# In-game visits start independently of the cold-start protocol.
var live:=false
var arrival:Dictionary={}
var describe:Callable
signal journal(data:Array)
var recovering:=false
var _address:=""
var _port:=Link.PORT
var _ticket:=""
var _tickets:Dictionary={}
var _reserved:Dictionary={}
var _last_rx:=0
var _last_seen:Dictionary={}
var _retry_at:=0
var _until:=0
var _heartbeat:=0
var _log:Array=[]
var _cursor_kills:=0
var _history_ready:=false
# Transport IDs can change. Only the initial, authenticated roster supplies
# hero data. Later position and membership updates fit a single datagram.
var _profiles:Dictionary={}
var _own_seat:=0
var _seats:Dictionary={}
var _revision:=0
var _presence:Array=[]
var peer: ENetMultiplayerPeer
var me := 0
var code := ""
var notice := ""
var heroes := {}
var zones := {}
var started := false
var party_size := 1
var world_seed := 0
var level := 1
var difficulty := 0
var _card := {}
var _deadline := 0
var _waiting := {}
var _gone:Array[int]=[]
var _counts := {}
var _window := 0
var _sent := false
var here := ""
var _owners := {}
var history := {}

static func number(n:Variant,low:float,high:float)->bool:
	return (n is float or n is int) and is_finite(n) and n>=low and n<=high

static func card(row:Dictionary)->Dictionary:
	var cls:Variant=row.get("classId")
	var title:Variant=row.get("name")
	var look:Variant=row.get("appearance",{})
	if not cls is String or not Link.Classes.valid(cls) or not Look.valid(cls,look):return {}
	if not title is String or title.length()>40 or title.strip_edges().is_empty():return {}
	if not number(row.get("level"),1,70) or not number(row.get("difficulty"),0,3):return {}
	return {"name":title.strip_escapes(),"level":int(row.level),"difficulty":int(row.difficulty),"classId":cls,"appearance":Look.normalized(cls,look)}

func open(ip:String,hero:Dictionary,host:bool,key:String="",port:int=Link.PORT)->bool:
	if peer!=null or started or not Link.private_ip(ip):return false
	_address=ip
	_port=port
	_card=card(hero)
	if _card.is_empty() or (not host and not Link.valid_invite(key)):return false
	process_mode=PROCESS_MODE_ALWAYS
	peer=ENetMultiplayerPeer.new()
	peer.peer_disconnected.connect(func(id:int):_gone.append(id))
	_sent=false
	notice=""
	if host:
		peer.set_bind_ip(ip)
		peer.peer_connected.connect(func(id:int):_waiting[id]=Time.get_ticks_msec()+10000)
		if peer.create_server(port,2*(LIMIT-1))!=OK:
			stop("No se pudo abrir el puerto UDP.")
			return false
		code=Crypto.new().generate_random_bytes(5).hex_encode().to_upper()
		me=1
		heroes[me]=_card
	else:
		if peer.create_client(ip,port)!=OK:
			stop("No se pudo conectar.")
			return false
		me=peer.get_unique_id()
		code=key.to_upper()
		_deadline=Time.get_ticks_msec()+14000
	changed.emit()
	return true

func invite(ip:String,hero:Dictionary,seed:int,port:int=Link.PORT)->bool:
	if seed<0 or seed>4294967295 or not open(ip,hero,true,"",port):return false
	live=true
	world_seed=seed
	_launch()
	return true

func _goodbye()->void:
	# A visit may already have a seat while welcome is still in flight.
	# The reliable leave follows the visit on the same ordered channel.
	if not started and not (live and me!=1 and _sent):return
	if peer==null or recovering or peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:return
	if me==1:
		for id in heroes:
			if id!=1:_send(id,["closed"])
	else:_send(1,["leave"])
	if peer.host!=null:peer.host.flush()
	# Keep the outgoing socket alive briefly. close() discards queued ENet
	# packets before the other end has a chance to read a voluntary leave.
	if is_inside_tree():
		var closing:=peer
		peer=null
		get_tree().create_timer(.35).timeout.connect(func():closing.close())

func stop(reason:String="")->void:
	_goodbye()
	recovering=false
	_ticket=""
	_tickets.clear()
	_reserved.clear()
	_profiles.clear()
	_seats.clear()
	_presence.clear()
	_revision=0
	_last_seen.clear()
	if peer!=null:
		var old:=peer
		peer=null
		old.close()
	notice=reason
	code=""
	_waiting.clear()
	_counts.clear()
	heroes.clear()
	zones.clear()
	_owners.clear()
	if started:heroes[me]=_card
	changed.emit()

func _exit_tree()->void:
	_goodbye()
	if peer!=null:peer.close()
	peer=null

func _lost(id:int)->void:
	if peer==null:return
	if me!=1:
		if id==1:_retry()
		return
	_waiting.erase(id)
	_last_seen.erase(id)
	if live and heroes.has(id) and not _tickets.has(id):_profiles.erase(_seats[id])
	if started and heroes.has(id) and _tickets.has(id):
		_reserved[_tickets[id]]=[Time.get_ticks_msec()+GRACE_MS,_seats[id]]
	_tickets.erase(id)
	_seats.erase(id)
	if heroes.erase(id):
		zones.erase(id)
		_roster()

func _send(id:int,data:Array,reliable:bool=true)->void:
	if peer==null or id in _gone or peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:return
	var payload:=JSON.stringify(data).to_utf8_buffer()
	if payload.size()>MAX_PACKET_BYTES:return
	peer.set_target_peer(id)
	peer.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	peer.put_packet(payload)

func _roster()->void:
	if live:party_size=heroes.size()
	var rows:Array=[]
	if started:
		_revision+=1
		for id in heroes:rows.append([id,_seats[id],zones.get(id,"")])
		_presence=["party",world_seed,_revision,rows]
	else:
		for id in heroes:rows.append([id,heroes[id],zones.get(id,"")])
	_elect()
	for id in heroes:
		if id!=1:_send(id,_presence if started else ["roster",rows,world_seed,party_size])
	changed.emit()

func _elect()->void:
	_owners.clear()
	for id in zones:
		var place:String=zones[id]
		_owners[place]=mini(id,_owners.get(place,id))

func begin()->void:
	if me!=1 or started or heroes.size()<2:return
	party_size=heroes.size()
	world_seed=randi_range(1,2147483646)
	# A new transport may only reclaim a previously authenticated slot.
	for id in heroes:
		if id==1:continue
		_tickets[id]=Crypto.new().generate_random_bytes(24).hex_encode()
		_last_seen[id]=Time.get_ticks_msec()
		_send(id,["ticket",_tickets[id]])
	_roster()
	_launch()

func _launch()->void:
	started=true
	_own_seat=me
	_profiles=heroes.duplicate(true)
	for id in heroes:_seats[id]=id
	_last_rx=Time.get_ticks_msec()
	if not live or me!=1:code=""
	level=heroes[1].level
	difficulty=heroes[1].difficulty
	launched.emit()

func enter(place:String)->void:
	here=place
	if peer==null or recovering:return
	if me==1:
		zones[me]=place
		_roster()
	else:_send(1,["area",place])

func authority()->bool:
	return not recovering and (peer==null or (zones.get(me,"")==here and _owners.get(here,0)==me))

func publish(event:Array)->void:
	if recovering or peer==null or here.is_empty():return
	if me==1:_route(1,here,event)
	else:_send(1,["event",here,event],event[0] not in ["pose","actors"])

func _remember(place:String,event:Array)->bool:
	if event.size()!=3 or not event[1] is String or not event[2] is String or event[1].length()>180 or event[2].length()>96:return false
	if not history.has(place):
		if history.size()>=128:return false
		history[place]={}
	if history[place].has(event[1]) or history[place].size()>=8192:return false
	history[place][event[1]]=event[2]
	if me==1:_log.append([place,event[1],event[2]])
	else:_cursor_kills+=1
	return true

func _route(id:int,place:String,event:Array)->void:
	if zones.get(id,"")!=place or place.is_empty() or event.is_empty() or not event[0] is String:return
	var kind:String=event[0]
	if kind not in ["pose","actors","hit","kill","hurt"]:return
	var owner:int=_owners.get(place,0)
	if kind in ["actors","kill","hurt"] and id!=owner:return
	if kind=="kill" and not _remember(place,event):return
	for dest in heroes:
		if dest==id:
			if kind=="kill" and id!=1:_send(id,["past",place,event])
			continue
		if kind=="hit" and dest!=owner:continue
		if zones.get(dest,"")!=place:
			if kind=="kill" and dest!=1:_send(dest,["past",place,event])
			continue
		if dest==1:
			if here==place:received.emit(id,event)
		else:_send(dest,["forward",id,place,event],kind not in ["pose","actors"])

func seconds_left()->int:
	return maxi(0,ceili((_until-Time.get_ticks_msec())/1000.0))

func _retry()->void:
	if not started or _ticket.is_empty():
		stop("Se perdió la conexión con el anfitrión.")
		return
	var now:=Time.get_ticks_msec()
	if not recovering:
		recovering=true
		_until=now+GRACE_MS
		notice="Reconectando"
		zones.clear()
		_owners.clear()
		changed.emit()
	if peer!=null:peer.close()
	peer=null
	_gone.clear()
	_history_ready=false
	_retry_at=now+450

func _dial(now:int)->void:
	if now>=_until:
		stop("No se recuperó la conexión. Seguís en local.")
		return
	if peer!=null:
		if now>_deadline:_retry()
		return
	if now<_retry_at:return
	_sent=false
	peer=ENetMultiplayerPeer.new()
	peer.peer_disconnected.connect(func(id:int):_gone.append(id))
	if peer.create_client(_address,_port)!=OK:
		_retry()
		return
	me=peer.get_unique_id()
	_deadline=now+3200

# Reliable packets are ordered. Bound each batch by both encoded bytes and
# receipt count. The offset includes the prefix committed before a reconnect.
func _send_history(id:int,start:int)->void:
	var offset:=start
	while offset<_log.size():
		var end:=mini(offset+HISTORY_ROWS,_log.size())
		var batch:=["catchup",offset,_log.slice(offset,end)]
		while JSON.stringify(batch).to_utf8_buffer().size()>MAX_PACKET_BYTES:
			if end==offset+1:return
			end=offset+((end-offset)>>1)
			batch[2]=_log.slice(offset,end)
		_send(id,batch)
		offset=end
	_send(id,["synced",_log.size()])

func _receive_history(p:Array)->void:
	if _history_ready:return
	if p[0]=="synced":
		_history_ready=p.size()==2 and number(p[1],_cursor_kills,_cursor_kills)
		return
	if p.size()!=3 or not number(p[1],_cursor_kills,_cursor_kills) or not p[2] is Array or p[2].size()>HISTORY_ROWS:return
	for row in p[2]:
		if not row is Array or row.size()!=3 or not row[0] is String or row[0].length()>160:return
		if not _remember(row[0],["kill",row[1],row[2]]):return
		if row[0]==here:received.emit(1,["retire",row[1],row[2]])

func _resume_journal()->Array:
	return describe.call().get("journal",[]) if describe.is_valid() else []

func _resume(id:int,p:Array)->void:
	if p.size()!=5 or p[0]!="resume" or p[1]!=Link.BUILD or not p[2] is String or not p[3] is String or p[3].length()>160 or not number(p[4],0,_log.size()):return
	var ticket:String=p[2]
	var now:=Time.get_ticks_msec()
	var previous:int=_tickets.find_key(ticket) if _tickets.values().has(ticket) else 0
	if previous!=0:
		# The old connection may still exist on the host after a local outage.
		peer.disconnect_peer(previous,true)
		_lost(previous)
	var saved:Array=_reserved.get(ticket,[])
	if saved.is_empty() or now>=saved[0] or heroes.size()>=(LIMIT if live else party_size):return
	_reserved.erase(ticket)
	_waiting.erase(id)
	_seats[id]=saved[1]
	heroes[id]=_profiles[saved[1]]
	zones[id]=p[3]
	_tickets[id]=ticket
	_last_seen[id]=now
	# Reliable ordered batches precede the roster. Restore only deaths that
	# were missed. The client cannot request XP or change another save.
	if live:
		for dest in heroes:
			if dest!=1:_send_profiles(dest)
		_send(id,["journal",_resume_journal()])
	_send_history(id,int(p[4]))
	_roster()

func _send_profiles(dest:int)->void:
	var rows:Array=[]
	for id in heroes:rows.append([_seats[id],heroes[id]])
	_send(dest,["profiles",rows])

# Only occupied and unexpired seats count. Never expose tickets or seat IDs.
func capacity()->Dictionary:
	var now:=Time.get_ticks_msec()
	var held:=0
	var next_ms:=GRACE_MS
	for slot in _reserved.values():
		var left:int=slot[0]-now
		if left<=0:continue
		held+=1
		next_ms=mini(next_ms,left)
	return {"free":maxi(0,LIMIT-heroes.size()-held),"reserved":held,"seconds":ceili(next_ms/1000.0) if held>0 else 0}

func _expire_reservations(now:int)->void:
	for key in _reserved.keys():
		if now>=_reserved[key][0]:
			if live:_profiles.erase(_reserved[key][1])
			_reserved.erase(key)

# Only local strings may reach the UI. Unknown reasons include older peers.
static func denial_message(reason:Variant)->String:
	if reason is String:
		match reason:
			"version":return "Versiones distintas. Actualicen play/godot en ambas PC y reinicien el juego."
			"code":return "Código incorrecto. Pedí al anfitrión que copie la invitación actual."
			"full":return "Sala llena. Ya hay cuatro jugadores."
			"reserved":return "Sin plazas libres. Hay plazas reservadas para reconexión. Probá en unos segundos."
			"busy":return "El anfitrión no puede recibir visitas ahora. Esperá a que vuelva al refugio o al campo."
			"hero":return "No se pudo validar el personaje. Volvé al salón y revisá el perfil."
			"state":return "No se pudo transferir el mapa del anfitrión. Conservás tu partida."
	return "No se pudo entrar. Revisen la versión y la invitación."

func _admit(id:int,p:Array)->String:
	if p.size()!=4 or not p[1] is String or not p[2] is String:return "invalid"
	if p[1]!=Link.BUILD:return "version"
	if p[2]!=code:return "code"
	# Do not reveal the room state until the shared invitation matches.
	_expire_reservations(Time.get_ticks_msec())
	if heroes.size()>=LIMIT:return "full"
	if heroes.size()+_reserved.size()>=LIMIT:return "reserved"
	if _profiles.has(id) or not describe.is_valid():return "busy"
	if not p[3] is Dictionary:return "hero"
	var hero:=card(p[3])
	if hero.is_empty():return "hero"
	var state:Dictionary=describe.call()
	if state.is_empty():return "busy"
	if JSON.stringify(state).to_utf8_buffer().size()>8000:return "state"
	_waiting.erase(id)
	_tickets[id]=Crypto.new().generate_random_bytes(24).hex_encode()
	_last_seen[id]=Time.get_ticks_msec()
	heroes[id]=hero
	_seats[id]=id
	_profiles[id]=hero
	_send(id,["ticket",_tickets[id]])
	for dest in heroes:
		if dest!=1:_send_profiles(dest)
	# Ordered history is applied silently before the visitor can attack.
	_send_history(id,0)
	_send(id,["welcome",world_seed,state])
	_roster()
	return ""

func _server(id:int,p:Array)->void:
	if not heroes.has(id):
		if not _waiting.has(id):return
		if started:
			var reason:="invalid"
			if live and p[0]=="visit":reason=_admit(id,p)
			else:_resume(id,p)
			if _waiting.has(id):
				_send(id,["denied",reason])
				_waiting[id]=Time.get_ticks_msec()+350
			return
		if p.size()!=4 or p[0]!="join" or heroes.size()>=LIMIT:return
		if p[1]!=Link.BUILD or p[2]!=code or not p[3] is Dictionary:
			_send(id,["denied"])
			_waiting[id]=Time.get_ticks_msec()+400
			return
		var hero:=card(p[3])
		if hero.is_empty():return
		_waiting.erase(id)
		heroes[id]=hero
		_roster()
	elif started and p[0]=="leave":
		_tickets.erase(id)
		peer.disconnect_peer(id,true)
		_lost(id)
	elif started and p.size()==2 and p[0]=="area" and p[1] is String and p[1].length()<=160:
		zones[id]=p[1]
		_roster()
	elif started and p.size()==3 and p[0]=="event" and p[1] is String and p[2] is Array:
		_route(id,p[1],p[2])

func _apply_party(p:Array)->void:
	if p.size()!=4 or p[1]!=world_seed or not number(p[2],1,2147483647) or int(p[2])<=_revision:return
	if not p[3] is Array or p[3].size()>(LIMIT if live else party_size):return
	var seats:Dictionary={}
	var places:Dictionary={}
	var group:Dictionary={}
	for row in p[3]:
		if not row is Array or row.size()!=3 or not number(row[0],1,2147483647) or not number(row[1],1,2147483647) or not row[2] is String or row[2].length()>160:return
		var id:=int(row[0])
		var seat:=int(row[1])
		if not _profiles.has(seat) or seats.has(id) or seat in seats.values():return
		seats[id]=seat
		places[id]=row[2]
		group[id]=_profiles[seat]
	if seats.get(1)!=1 or seats.get(me)!=_own_seat:return
	if recovering:
		# The ordered assignment follows all missing defeat receipts.
		if not _history_ready or p[0]!="party" or places[me]!=here:return
		recovering=false
		notice=""
	_revision=int(p[2])
	_seats=seats
	heroes=group
	if live:party_size=group.size()
	zones=places
	_elect()
	changed.emit()

func _client(p:Array)->void:
	if live and p[0]=="profiles" and p.size()==2 and p[1] is Array and p[1].size()<=LIMIT:
		var profiles:Dictionary={}
		for row in p[1]:
			if not row is Array or row.size()!=2 or not number(row[0],1,2147483647) or not row[1] is Dictionary:return
			var hero:=card(row[1])
			if hero.is_empty():return
			profiles[int(row[0])]=hero
		_profiles=profiles
		return
	if live and not started and p[0]=="welcome" and p.size()==3 and number(p[1],0,4294967295) and p[2] is Dictionary:
		if not _history_ready or _ticket.is_empty() or not _profiles.has(me) or not _profiles.has(1):return
		world_seed=int(p[1])
		arrival=p[2]
		heroes=_profiles.duplicate(true)
		party_size=heroes.size()
		_launch()
		return
	if live and started and p[0]=="journal" and p.size()==2 and p[1] is Array:
		journal.emit(p[1])
		return
	if started and p[0] in ["party","pulse"]:
		_apply_party(p)
		return
	if started and p[0]=="closed":
		stop("El anfitrión cerró la sala. Seguís en local.")
		return
	if p[0]=="ticket" and not started and p.size()==2 and p[1] is String and p[1].length()==48:
		_ticket=p[1]
		return
	if (recovering or (live and not started and not _ticket.is_empty())) and p[0] in ["catchup","synced"]:
		_receive_history(p)
		return
	if p[0]=="denied" and recovering:
		stop("La reserva venció. Seguís en local.")
		return
	if p[0]=="denied" and not started:
		_sent=false
		stop(denial_message(p[1] if p.size()==2 else null) if live else "Versión o invitación incorrecta.")
	elif not live and not started and p[0]=="roster" and p.size()==4 and p[1] is Array and p[1].size()<=LIMIT and number(p[2],0,2147483647) and number(p[3],1,LIMIT):
		var next:Dictionary={}
		var places:Dictionary={}
		for row in p[1]:
			if not row is Array or row.size()!=3 or not number(row[0],1,2147483647) or not row[1] is Dictionary or not row[2] is String:return
			var hero:=card(row[1])
			if hero.is_empty():return
			next[int(row[0])]=hero
			places[int(row[0])]=row[2]
		if not next.has(1) or not next.has(me):return
		zones=places
		heroes=next
		_elect()
		changed.emit()
		if not started and p[2]>0 and int(p[3])==heroes.size():
			world_seed=int(p[2])
			party_size=int(p[3])
			_launch()
	elif started and p.size()==3 and p[0]=="past" and p[1] is String and p[2] is Array:
		if _remember(p[1],p[2]) and here==p[1]:received.emit(1,["retire",p[2][1],p[2][2]])
	elif started and p.size()==4 and p[0]=="forward" and p[2] is String and number(p[1],1,2147483647) and p[3] is Array:
		if not p[3].is_empty() and p[3][0]=="kill" and not _remember(p[2],p[3]):return
		if p[2]!=here:return
		var sender:=int(p[1])
		if heroes.has(sender) and zones.get(sender)!=null and zones[sender]==here and not p[3].is_empty():
			if p[3][0] in ["pose","hit"] or _owners.get(here)==sender:received.emit(sender,p[3])

func _process(_delta:float)->void:
	var now:=Time.get_ticks_msec()
	if recovering:_dial(now)
	if peer==null:return
	if peer.get_connection_status()!=MultiplayerPeer.CONNECTION_DISCONNECTED:peer.poll()
	while not _gone.is_empty():_lost(_gone.pop_back())
	if peer==null:return
	if peer.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED or (me!=1 and heroes.is_empty() and now>_deadline):
		if started and me!=1:_retry()
		elif live and me!=1:stop("Sin respuesta. Revisen la IPv4, la LAN o VPN privada y el permiso para UDP %d."%_port)
		else:stop("No se pudo mantener la conexión.")
		return
	for id in _waiting.keys():
		if now>_waiting[id]:
			_waiting.erase(id)
			peer.disconnect_peer(id,true)
	if me!=1 and not _sent and peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
		_sent=true
		if recovering:_send(1,["resume",Link.BUILD,_ticket,here,_cursor_kills])
		else:_send(1,["visit" if live else "join",Link.BUILD,code,_card])
	if now-_window>=1000:
		_window=now
		_counts.clear()
	for i in range(192):
		if peer==null or peer.get_available_packet_count()<=0:break
		# Leave reliable host packets queued until the next processing window.
		# Keep per-sender policing on the server for independent guests.
		if me!=1 and int(_counts.get(1,0))>=MAX_PACKETS_PER_SECOND:break
		var id:=peer.get_packet_peer()
		var bytes:=peer.get_packet()
		_counts[id]=int(_counts.get(id,0))+1
		if bytes.size()>MAX_PACKET_BYTES or _counts[id]>MAX_PACKETS_PER_SECOND or (me!=1 and id!=1):continue
		var json:=JSON.new()
		if json.parse(bytes.get_string_from_utf8())!=OK:continue
		var p:Variant=json.data
		if not p is Array or p.is_empty() or not p[0] is String:continue
		if me==1:
			if heroes.has(id):_last_seen[id]=now
			_server(id,p)
		else:
			_last_rx=now
			_client(p)
	if peer==null or not started or recovering:return
	if me!=1 and now-_last_rx>SILENCE_MS:
		_retry()
		return
	if now<_heartbeat:return
	_heartbeat=now+750
	if me!=1:
		_send(1,["ping"],false)
		return
	_expire_reservations(now)
	for id in heroes.keys():
		if id==1:continue
		if now-int(_last_seen.get(id,now))>SILENCE_MS:
			peer.disconnect_peer(id,true)
			_lost(id)
		elif not _presence.is_empty():_send(id,["pulse",world_seed,_revision,_presence[3]],false)
		else:_send(id,["ping"],false)
