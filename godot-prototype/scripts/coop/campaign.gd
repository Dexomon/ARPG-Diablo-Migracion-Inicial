extends "res://scripts/coop/campaign_link.gd"
const Ally=preload("res://scripts/coop/companion.gd")
const CLIPS:=["idle","walk","run","hit","dodge","attack","defeat","death","cast"]
var arena
var allies:Dictionary={}
var actors:Dictionary={}
var _timer:=0.0
var _zone_id:=0
var _pending:Dictionary={}
var _banner:Label
var _cursor:=0
var _sequence:=0
var _poses:Dictionary={}
var _held:=false
var _prior_modes:Dictionary={}
var _seconds:=-1
var home:Dictionary={}

func _hold(value:bool)->void:
	if value==_held:return
	if value:
		if not is_instance_valid(arena):return
		# Suspend only this guest's scene. The network and banner stay live.
		for node in [arena]+arena.get_children():
			_prior_modes[node]=node.process_mode
			node.process_mode=PROCESS_MODE_DISABLED
	else:
		for node in _prior_modes:
			if is_instance_valid(node):node.process_mode=_prior_modes[node]
		_prior_modes.clear()
	_held=value

func _exit_tree()->void:
	_hold(false)
	super._exit_tree()

func _input(event:InputEvent)->void:
	if recovering and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F10:
		get_viewport().set_input_as_handled()
		stop("Continuás en local.")

func attach(scene)->void:
	arena=scene
	received.connect(_event)
	changed.connect(_refresh)
	_banner=Label.new()
	var canvas:=CanvasLayer.new()
	canvas.layer=1
	add_child(canvas)
	canvas.add_child(_banner)
	_banner.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_banner.position=Vector2(14,78)
	_banner.add_theme_font_size_override("font_size",15)
	_banner.add_theme_color_override("font_color",Color("#ade8da"))
	_banner.add_theme_constant_override("outline_size",5)
	_sync_location()

func _place()->String:
	if arena.interior_view!=null:return "interior/%s/%d"%[arena.interior_view.layout.id,arena._refuge_act]
	if arena.in_refuge:return "refugio/"+str(arena._refuge_act)
	if arena.region_journey!=null:
		var map:Dictionary=arena.region_layout
		return "%s/%s/%d/%d/%d"%["pueblo" if is_instance_valid(arena._village) else "campo",map.zoneId,map.seed,map.level,map.difficultyIndex]
	var d:Dictionary=arena.dungeon_layout
	return "mazmorra/%s/%d/%d"%[d.get("activityId",""),d.get("seed",0),arena.party_visit]

func _sync_location()->void:
	var place:=_place()
	var zone:int=arena._zone.get_instance_id() if is_instance_valid(arena._zone) else 0
	if place==here and zone==_zone_id:return
	for ally in allies.values():
		if is_instance_valid(ally):ally.queue_free()
	allies.clear()
	_poses.clear()
	_pending.clear()
	_zone_id=zone
	enter(place)
	for id in history.get(place,{}):
		_apply_defeat(id,history[place][id],true)
	_refresh()

# Only display names from local catalogs. A remote area key is not UI text.
static func location_name(place:String)->String:
	const Stops = preload("res://scripts/integration/settlement/transit_catalog.gd")
	var parts := place.split("/")
	if parts.size()<2:return "En tránsito"
	var zone := parts[1]
	match parts[0]:
		"campo":
			if Stops.World.DISPLAY_NAMES.has(zone):return Stops.World.display_name(zone)
		"pueblo":
			if Stops.Places.PLACES.has(zone):return Stops.Places.PLACES[zone].name
		"refugio":
			if zone in ["0","1","2","3","4"]:return Stops.REFUGES[int(zone)]
		"interior":
			if zone in ["i0","i1","i2","i3"] and parts.size()==3 and parts[2] in ["0","1","2","3","4"]:
				return "%s · Acto %d"%[Stops.World.display_name(zone),int(parts[2])+1]
		"mazmorra":return "Mazmorra"
	return "En tránsito"

func _refresh()->void:
	if not is_instance_valid(arena):return
	for id in allies.keys():
		if not heroes.has(id) or zones.get(id)!=here:
			if is_instance_valid(allies[id]):allies[id].queue_free()
			allies.erase(id)
			_poses.erase(id)
	_hold(recovering)
	if recovering:
		_seconds=seconds_left()
		_banner.text="Reconectando · %d s   |   F10 para continuar en local"%_seconds
		return
	var lines:=PackedStringArray()
	for id in heroes:
		if id==me:continue
		var where:String=zones.get(id,"")
		var ally=allies.get(id)
		var state:String="%d / %d"%[ally.health.current,ally.health.maximum] if is_instance_valid(ally) else ("Llegando…" if where in [here,""] else location_name(where))
		lines.append(heroes[id].name+"  ·  "+state)
	_banner.text="\n".join(lines) if not lines.is_empty() else ("Mundo abierto · Esc → Amigos" if live and me==1 and peer!=null else "Grupo desconectado · seguís en local")

func register(enemy)->void:
	var id:String=enemy.get_meta("reward_id")
	actors[id]=enemy
	enemy.tree_exiting.connect(_forget_actor.bind(id,enemy),CONNECT_ONE_SHOT)
	if not enemy.has_meta("solo_hp"):
		enemy.set_meta("solo_hp",enemy.health.maximum)
		enemy.set_meta("solo_damage",enemy.damage_amount)
	scale_actor(enemy,party_size)

func _forget_actor(id:String,enemy)->void:
	if actors.get(id)==enemy:actors.erase(id)

func scale_actor(enemy,size:int)->void:
	if not is_instance_valid(enemy) or not enemy.health.alive():return
	var count:=size-1
	var hp:=maxi(1,roundi(enemy.get_meta("solo_hp")*(1.0+count*(.85 if enemy.boss else .55))))
	enemy.damage_amount=maxi(1,roundi(enemy.get_meta("solo_damage")*(1.0+.08*count)))
	if hp==enemy.health.maximum:return
	var fraction:float=float(enemy.health.current)/enemy.health.maximum
	enemy.health.maximum=hp
	enemy.health.current=clampi(roundi(hp*fraction),1,hp)
	if enemy.shield_capacity>0:
		var ratio:float=float(enemy.shield_remaining)/enemy.shield_capacity
		enemy.shield_capacity=maxi(1,roundi(hp*(.1 if enemy.boss else .5)))
		enemy.shield_remaining=0 if ratio<=0 else maxi(1,roundi(ratio*enemy.shield_capacity))
		enemy.shield_changed.emit(enemy.shield_remaining)
	enemy.health.changed.emit(enemy.health.current,hp)

func nearest(point:Vector3)->CharacterBody3D:
	var best:CharacterBody3D=arena.player
	var distance:=point.distance_squared_to(best.global_position) if best.health.alive() else INF
	for ally in allies.values():
		if not is_instance_valid(ally) or not ally.health.alive():continue
		var d:=point.distance_squared_to(ally.global_position)
		if d<distance:
			distance=d
			best=ally
	return best

func defeated(enemy)->void:
	if authority() and here==_place() and not history.get(here,{}).has(enemy.get_meta("reward_id")):
		publish(["kill",enemy.get_meta("reward_id"),enemy.creature_content.get("creatureId","")])

func _actor(id:String):
	var e=actors.get(id)
	if not is_instance_valid(e) or e.get_parent()!=arena._zone or not e.health.alive():return null
	return e

func _apply_defeat(id:String,species:String,past:bool=false)->void:
	var e=_actor(id)
	if e==null:
		if arena.region_journey!=null and arena.region_journey.defeated(id):return
		if _pending.size()<8192:_pending[id]=[species,past]
		return
	_pending.erase(id)
	if e.creature_content.get("creatureId","")!=species:return
	if past:e.set_meta("party_history",true)
	e.health.damage(e.health.current)

static func _pose_ok(p:Array)->bool:
	if p.size()<8 or not p[7] is String or not p[7] in CLIPS:return false
	for i in range(1,5):
		if not number(p[i],-100000,100000):return false
	return number(p[6],1,1e15) and number(p[5],0,p[6])

func _event(id:int,p:Array)->void:
	if not is_instance_valid(arena) or arena._transitioning or here!=_place() or p.is_empty():return
	match p[0]:
		"pose":
			if p.size()!=9 or not _pose_ok(p) or not number(p[8],0,2147483647) or p[8]<=_poses.get(id,-1):return
			_poses[id]=p[8]
			if not allies.has(id):
				var ally:=Ally.new()
				arena.add_child(ally)
				ally.setup(self,id,heroes[id])
				allies[id]=ally
			allies[id].pose(p)
		"hurt":
			if p.size()==4 and p[1]==me and number(p[2],1,1e12) and number(p[3],0,1):
				arena.player.receive_elemental_hit(int(p[2]),float(p[3]))
		"hit":
			if not authority() or p.size()!=3 or not p[1] is String or not number(p[2],1,1e12):return
			var e=_actor(p[1])
			var ally=allies.get(id)
			if e!=null and is_instance_valid(ally) and ally.health.alive() and ally.global_position.distance_squared_to(e.global_position)<=80*80:
				e.receive_hit(int(p[2]))
		"retire":
			if id==1 and p.size()==3 and p[1] is String and p[2] is String:_apply_defeat(p[1],p[2],true)
		"kill":
			if not authority() and p.size()==3 and p[1] is String and p[2] is String and p[1].length()<200 and p[2].length()<100:_apply_defeat(p[1],p[2])
		"actors":
			if authority() or p.size()!=2 or not p[1] is Array or p[1].size()>10:return
			for row in p[1]:
				if not row is Array or row.size()!=13 or not row[12] is Array or not row[0] is String or not _pose_ok(row) or not number(row[8],0,1e15) or not number(row[9],0,3) or not number(row[10],0,2147483647):continue
				var e=_actor(row[0])
				if e==null or row[5]<=0 or row[11]!=e.creature_content.get("creatureId",""):continue
				if e.get_meta("source",0)==id and e.get_meta("seq",-1)>=row[10]:continue
				e.set_meta("source",id)
				e.set_meta("seq",row[10])
				e.global_position=Vector3(row[1],row[2],row[3])
				e.visual.rotation.y=row[4]
				e.visual.play(row[7])
				if e.shield_remaining!=int(row[8]):
					e.shield_remaining=int(row[8])
					if is_instance_valid(e._shield_ring):e._shield_ring.visible=e.shield_remaining>0
					e.shield_changed.emit(e.shield_remaining)
				e.phase_stage=int(row[9])
				e.show_warning(row[12])
				if e.health.current!=int(row[5]) or e.health.maximum!=int(row[6]):
					e.health.maximum=int(row[6])
					e.health.current=int(row[5])
					e.health.changed.emit(e.health.current,e.health.maximum)

func _snapshot(e)->Array:
	var point:Vector3=e.global_position
	var clip:String=e.visual.current_clip
	return [e.get_meta("reward_id",""),snappedf(point.x,.01),snappedf(point.y,.01),snappedf(point.z,.01),snappedf(e.visual.rotation.y,.01),e.health.current,e.health.maximum,clip if clip in CLIPS else "idle"]

func _process(delta:float)->void:
	if not recovering and is_instance_valid(arena) and not arena._transitioning:_sync_location()
	super._process(delta)
	if recovering:
		if seconds_left()!=_seconds:_refresh()
		return
	if not is_instance_valid(arena) or arena._transitioning or peer==null:return
	_timer-=delta
	if _timer>0:return
	_timer=.05
	_sequence+=1
	publish(["pose"]+_snapshot(arena.player).slice(1)+[_sequence])
	if _sequence%5==0:_refresh()
	for id in _pending.keys():
		if _actor(id)!=null:_apply_defeat(id,_pending[id][0],_pending[id][1])
	if not authority():return
	if _sequence%2!=0 or allies.is_empty() or actors.is_empty():return
	var rows:Array=[]
	var keys:=actors.keys()
	var budget:=80
	for i in range(keys.size()):
		_cursor=(_cursor+1)%keys.size()
		var e=_actor(keys[_cursor])
		if e==null or e.region_dormant():continue
		if nearest(e.global_position).global_position.distance_squared_to(e.global_position)>85*85:continue
		rows.append(_snapshot(e)+[e.shield_remaining,e.phase_stage,_sequence,e.creature_content.get("creatureId",""),e.warning_frame()])
		budget-=1
		if rows.size()==10:
			publish(["actors",rows])
			rows=[]
		if budget==0:break
	if not rows.is_empty():publish(["actors",rows])
