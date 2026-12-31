extends Node
## Private ENet session. The host assigns identity and elects one simulation
## per area. No engine RPCs, object decoding, filesystem paths or save data.
signal launched
signal changed
signal received(sender:int, event:Array)
const Link = preload("res://scripts/coop/link.gd")
const Look = preload("res://scripts/character/appearance.gd")
const LIMIT := 4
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
	_card=card(hero)
	if _card.is_empty() or (not host and (key.length()!=10 or not key.is_valid_hex_number())):return false
	process_mode=PROCESS_MODE_ALWAYS
	peer=ENetMultiplayerPeer.new()
	peer.peer_disconnected.connect(func(id:int):_gone.append(id))
	_sent=false
	notice=""
	if host:
		peer.set_bind_ip(ip)
		peer.peer_connected.connect(func(id:int):_waiting[id]=Time.get_ticks_msec()+10000)
		if peer.create_server(port,LIMIT-1)!=OK:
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

func stop(reason:String="")->void:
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
	if peer!=null:peer.close()
	peer=null

func _lost(id:int)->void:
	if peer==null:return
	if me!=1:
		if id==1:stop("Se perdió la conexión con el anfitrión.")
		return
	_waiting.erase(id)
	if heroes.erase(id):
		zones.erase(id)
		_roster()

func _send(id:int,data:Array,reliable:bool=true)->void:
	if peer==null or peer.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED:return
	var payload:=JSON.stringify(data).to_utf8_buffer()
	if payload.size()>8192:return
	peer.set_target_peer(id)
	peer.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	peer.put_packet(payload)

func _roster()->void:
	var rows: Array=[]
	for id in heroes:rows.append([id,heroes[id],zones.get(id,"")])
	_elect()
	for id in heroes:
		if id!=1:_send(id,["roster",rows,world_seed,party_size])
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
	peer.refuse_new_connections=true
	_roster()
	_launch()

func _launch()->void:
	started=true
	code=""
	level=heroes[1].level
	difficulty=heroes[1].difficulty
	launched.emit()

func enter(place:String)->void:
	here=place
	if peer==null:return
	if me==1:
		zones[me]=place
		_roster()
	else:_send(1,["area",place])

func authority()->bool:
	return peer==null or (zones.get(me,"")==here and _owners.get(here,0)==me)

func publish(event:Array)->void:
	if peer==null or here.is_empty():return
	if me==1:_route(1,here,event)
	else:_send(1,["event",here,event],event[0] not in ["pose","actors"])

func _remember(place:String,event:Array)->bool:
	if event.size()!=3 or not event[1] is String or not event[2] is String or event[1].length()>180 or event[2].length()>96:return false
	if not history.has(place):
		if history.size()>=128:return false
		history[place]={}
	if history[place].has(event[1]) or history[place].size()>=8192:return false
	history[place][event[1]]=event[2]
	return true

func _route(id:int,place:String,event:Array)->void:
	if zones.get(id,"")!=place or place.is_empty() or event.is_empty() or not event[0] is String:return
	var kind:String=event[0]
	if kind not in ["pose","actors","hit","kill","hurt"]:return
	var owner:int=_owners.get(place,0)
	if kind in ["actors","kill","hurt"] and id!=owner:return
	if kind=="kill" and not _remember(place,event):return
	for dest in heroes:
		if dest==id or (kind=="hit" and dest!=owner):continue
		if zones.get(dest,"")!=place:
			if kind=="kill" and dest!=1:_send(dest,["past",place,event])
			continue
		if dest==1:
			if here==place:received.emit(id,event)
		else:_send(dest,["forward",id,place,event],kind not in ["pose","actors"])

func _server(id:int,p:Array)->void:
	if not heroes.has(id):
		if started or not _waiting.has(id) or p.size()!=4 or p[0]!="join":return
		if p[1]!=Link.BUILD or p[2]!=code or not p[3] is Dictionary:
			_send(id,["denied"])
			_waiting[id]=Time.get_ticks_msec()+400
			return
		var hero:=card(p[3])
		if hero.is_empty():return
		_waiting.erase(id)
		heroes[id]=hero
		_roster()
	elif started and p.size()==2 and p[0]=="area" and p[1] is String and p[1].length()<=160:
		zones[id]=p[1]
		_roster()
	elif started and p.size()==3 and p[0]=="event" and p[1] is String and p[2] is Array:
		_route(id,p[1],p[2])

func _client(p:Array)->void:
	if p[0]=="denied" and not started:
		stop("Versión o invitación incorrecta.")
	elif p[0]=="roster" and p.size()==4 and p[1] is Array and p[1].size()<=LIMIT and number(p[2],0,2147483647) and number(p[3],1,LIMIT):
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
	if peer==null:return
	var now:=Time.get_ticks_msec()
	if peer.get_connection_status()!=MultiplayerPeer.CONNECTION_DISCONNECTED:peer.poll()
	while not _gone.is_empty():_lost(_gone.pop_back())
	if peer==null:return
	if peer.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED or (me!=1 and heroes.is_empty() and now>_deadline):
		stop("No se pudo mantener la conexión.")
		return
	for id in _waiting.keys():
		if now>_waiting[id]:
			_waiting.erase(id)
			peer.disconnect_peer(id,true)
	if me!=1 and not _sent and peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
		_sent=true
		_send(1,["join",Link.BUILD,code,_card])
	if now-_window>=1000:
		_window=now
		_counts.clear()
	for i in range(192):
		if peer==null or peer.get_available_packet_count()<=0:break
		var id:=peer.get_packet_peer()
		var bytes:=peer.get_packet()
		_counts[id]=int(_counts.get(id,0))+1
		if bytes.size()>8192 or _counts[id]>512 or (me!=1 and id!=1):continue
		var json:=JSON.new()
		if json.parse(bytes.get_string_from_utf8())!=OK:continue
		var p:Variant=json.data
		if not p is Array or p.is_empty() or not p[0] is String:continue
		if me==1:_server(id,p)
		else:_client(p)
