extends "res://scripts/coop/campaign.gd"
## Network lifetime is independent of the title, roster and normal save slots.
const Actor=preload("res://scripts/coop/campaign_enemy.gd")
const Bridge=preload("res://scripts/integration/region_scene_bridge.gd")
const Story=preload("res://scripts/integration/campaign/campaign_session.gd")
const Transit=preload("res://scripts/integration/settlement/transit_catalog.gd")
var _size:=1
var _story_key:=""
var _closing:=false

class VisitorStory extends Story:
	# Guest interactions and shared kills must not advance a private diary.
	func record(_kind:String,_target:String,_zone:String,_event:String)->bool:
		return false

func _hero(w)->Dictionary:
	return {"name":w.display_name if not w.display_name.is_empty() else w.Classes.definition(w.selected_class).name,"classId":w.selected_class,"appearance":w.player.appearance,"level":w.inventory.level,"difficulty":w.next_difficulty}

func host_world(w,ip:String,port:int)->bool:
	if not w._can_visit() or w.party!=null:return false
	var seed:int=randi() if w._world_session==null else w._world_session.seed
	if not invite(ip,_hero(w),seed,port):return false
	w.party=self
	describe=_describe
	w.party_visit=0
	var session=w._world_session
	if session!=null:
		session.party_level=level
		for data in session._prepared.values():
			var map:Dictionary=data.layout
			var place:="campo/%s/%d/%d/%d"%[map.zoneId,map.seed,map.level,map.difficultyIndex]
			for member in data.members:
				if session.defeated(member.id):_remember(place,["kill",member.id,data.creatures[member.id].creatureId])
	for enemy in w._zone.get_children():
		if enemy is Actor and enemy.health.alive():
			enemy.party=self
			register(enemy)
	attach(w)
	changed.connect(_resize)
	w._sync_menu_pause()
	w.hud.notice.text="Mundo abierto · Esc → Amigos para copiar la invitación."
	return true

func visit_world(w,ip:String,key:String,port:int)->bool:
	if not w._can_visit() or w.party!=null:return false
	live=true
	launched.connect(_arrive.bind(w),CONNECT_ONE_SHOT)
	return open(ip,_hero(w),false,key,port)

func _resize()->void:
	if not is_instance_valid(arena) or _size==party_size:return
	_size=party_size
	for actor in actors.values():scale_actor(actor,_size)
	var session=arena._world_session
	if session==null:return
	var extra:Array=session.expand_groups(_size)
	if arena.region_journey==null or extra.is_empty():return
	var data:Dictionary=session._prepared[session.zone()]
	for row in extra:
		if session.defeated(row.id):continue
		arena._region_spawn_pending.append({"pos":arena.region_view.position_for_member(row),"spawn":row,"profile":data.profiles[row.id],"creature":data.creatures[row.id]})
		arena.remaining+=1

func _journal()->Array:
	var c=arena.campaign
	# Send only public objective evidence. Reconstruct the ordered journal
	# locally using the catalog, without host IDs, save paths or inventory.
	var events:Array=[]
	for e in c._state.receipts:
		var proof:Dictionary=c._ledger[e.id]
		events.append([proof.zoneId,e.id] if proof.objectiveId=="camp-0-elites" else proof.zoneId)
	return [events,c.elites.bindings,arena.waypoint_zones,arena.settlement_transit]

func _story(data:Variant):
	if not data is Array or data.size()!=4 or not data[0] is Array or data[0].size()>Story.Progress.MAX_RECEIPTS:return null
	if not data[2] is Array or data[2].size()>5 or not Transit.valid_discoveries(data[3]):return null
	for z in data[2]:
		if not z is String or z not in ["f0","f1","f2","f3","f4"]:return null
	var story:=VisitorStory.new()
	if not story.configure("visit"):return null
	for row in data[0]:
		var obj:=story.current()
		if obj.is_empty():return null
		var zone:Variant=row
		var id:="visit/"+str(story._state.revision)
		if obj.id=="camp-0-elites":
			if not row is Array or row.size()!=2 or not row[1] is String:return null
			zone=row[0]
			id=row[1]
		if not zone is String:return null
		var event:={"id":id,"kind":obj.kind,"targetId":obj.targetId,"count":1}
		story._ledger[id]={"event":event,"zoneId":zone,"objectiveId":obj.id}
		Story.Progress._apply_one(story._state,event,obj)
	var auth:={"characterId":"visit","activeCharacterId":"visit","events":story._ledger}
	if not Story.Progress.validate(story._state,auth) or not story.elites.restore(story,data[1]):return null
	return story

func _update_story(data:Array)->void:
	if not is_instance_valid(arena) or home.is_empty():return
	var story=_story(data)
	if story==null:return
	if arena.campaign.tracked==story.current().get("id",""):story.tracked=arena.campaign.tracked
	arena.campaign=story
	if arena._world_session!=null:arena._world_session.campaign=story
	var destinations_changed: bool = arena.waypoint_zones!=data[2] or arena.settlement_transit!=data[3]
	arena.waypoint_zones=data[2]
	arena.settlement_transit=data[3]
	if arena.campaign_panel.panel.visible:arena.campaign_panel.refresh_visit()
	arena._update_waypoint_appearance()
	arena._update_waypoint_maps()
	# Refresh both authorities only when travel state changed. An unrelated
	# kill must not reset a selection or interrupt a confirmation.
	if destinations_changed and is_instance_valid(arena.waypoint_panel) and arena.waypoint_panel.panel.visible:
		arena.waypoint_panel.refresh(true)

# A reserved seat only needs the public journal. A transition or dungeon
# blocks new arrivals, but must not drop updates for a returning player.
func _resume_journal()->Array:
	return _journal() if is_instance_valid(arena) and arena.campaign!=null else []

func _describe()->Dictionary:
	if not is_instance_valid(arena) or not arena._can_visit():return {}
	var maps:Dictionary={}
	if arena._world_session!=null:
		for data in arena._world_session._prepared.values():
			var m:Dictionary=data.layout
			maps[m.zoneId]=[m.seed,m.level,m.difficultyIndex,data.get("group_count",1)]
	return {"journal":_journal(),"maps":maps,"act":arena._refuge_act,"zone":arena.region_layout.get("zoneId",""),"village":is_instance_valid(arena._village),"interior":arena.interior_view.layout.id if arena.interior_view!=null else "","salt":arena._trip_salt,"visit":arena.party_visit}

func _prepare(w)->Dictionary:
	var story=_story(arrival.get("journal"))
	if story==null or not number(arrival.get("act"),0,4) or not number(arrival.get("visit"),0,1000000) or not number(arrival.get("salt"),0,9007199254740991):return {}
	if not arrival.get("maps") is Dictionary or not arrival.get("zone") is String or not arrival.get("village") is bool or not arrival.get("interior") is String:return {}
	var session:=Bridge.new()
	if not session.configure("world:"+Crypto.new().generate_random_bytes(16).hex_encode(),world_seed,difficulty):return {}
	session.party_level=level
	session.party_size=party_size
	session.campaign=story
	for z in arrival.maps:
		var row:Variant=arrival.maps[z]
		if Bridge.Catalog.get_region(z).is_empty() or not row is Array or row.size()!=4 or not number(row[0],0,4294967295) or not number(row[1],1,70) or not number(row[2],0,3) or not number(row[3],1,LIMIT):return {}
		session.visit_layouts[z]={"seed":int(row[0]),"level":int(row[1]),"difficultyIndex":int(row[2]),"count":int(row[3])}
	var result:={"session":session}
	var dest:String=arrival.zone
	if dest.is_empty():
		if not arrival.interior.is_empty() and (not w.RefugeView.LOCATIONS.has(arrival.interior) or w.Interior.Catalog.get_interior(arrival.interior).is_empty()):return {}
		return result
	if not session.visit_layouts.has(dest) or (arrival.village and not w.Village.PLACES.has(dest)):return {}
	# Use a single-use normal transit permit. Never enable admin travel.
	session.travel.permit_settlement(dest)
	var lv:int=session.visit_layouts[dest].level
	var prep:=session.prepare(dest,lv,w.battle,false,true)
	if prep.is_empty() or not session.commit(prep,lv,w.battle):return {}
	var view=w.RegionView.new()
	if not view.configure(prep.layout):
		view.free()
		return {}
	var m:Dictionary=prep.layout
	var past:Dictionary=history.get("campo/%s/%d/%d/%d"%[dest,m.seed,m.level,m.difficultyIndex],{})
	for row in prep.members:
		if past.has(row.id):session.record_defeat(row.id)
	result.view=view
	result.prep=prep
	return result

func _arrive(w)->void:
	var incoming:=_prepare(w) if w._can_visit() and w.party==null else {}
	if incoming.is_empty():
		stop("No se pudo preparar la visita. Conservás tu partida.")
		return
	w.party=self
	arena=w
	w._transitioning=true
	w._close_panels()
	w._dispose_world()
	if w._world_session!=null:w._world_session.park_at_refuge()
	home={"campaign":w.campaign,"waypoints":w.waypoint_zones,"transit":w.settlement_transit,"difficulty":w.next_difficulty,"session":w._world_session,"memory":w._field_memory,"travelers":w._travelers,"shields":w._regional_shields,"salt":w._trip_salt,"rewards":w._world_rewards,"run":w._world_run_id,"act":w._refuge_act,"visit":w.party_visit}
	w._world_session=incoming.session
	w.campaign=incoming.session.campaign
	w.waypoint_zones=arrival.journal[2]
	w.settlement_transit=arrival.journal[3]
	w.next_difficulty=difficulty
	w.difficulty=difficulty
	w.workshop.difficulty=difficulty
	w._field_memory=w.FieldMemory.new()
	w._travelers={}
	w._regional_shields={}
	w._refuge_act=int(arrival.act)
	w._trip_salt=int(arrival.salt) if not arrival.maps.is_empty() else world_seed
	w.party_visit=int(arrival.visit)
	w._fresh_run("region")
	w._world_run_id=w._run_id
	w._world_rewards=w.reward_issuer
	w.region_journey=null
	if incoming.has("view"):
		w.region_journey=incoming.session
		w._enter_region(incoming.prep,incoming.view,true)
		if arrival.village:w._enter_village_from_transit()
	else:
		w._build_refuge(w._refuge_act)
		w._snap_camera()
	w._transitioning=false
	if not arrival.interior.is_empty() and w.in_refuge:
		w.player.global_position=w.RefugeView.LOCATIONS[arrival.interior]+Vector3.UP*.1
		w._enter_interior(arrival.interior)
	_size=party_size
	attach(w)
	journal.connect(_update_story)
	changed.connect(_resize)
	w.hud.notice.text="En el mundo de %s · Esc → Amigos para volver a tu refugio."%heroes[1].name

func _restore_home()->void:
	var w=arena
	w._transitioning=true
	w._dispose_world()
	w.dungeon_run=null
	w._dungeon_goal=null
	w.dungeon_layout={}
	w.dungeon_view=null
	w.dungeon_portal=null
	w.dungeon_minimap.hide()
	w.region_journey=null
	w._fresh_run("refuge")
	w.campaign=home.campaign
	w.waypoint_zones=home.waypoints
	w.settlement_transit=home.transit
	w.difficulty=home.difficulty
	w.next_difficulty=home.difficulty
	w.workshop.difficulty=home.difficulty
	w._field_memory=home.memory
	w._travelers=home.travelers
	w._regional_shields=home.shields
	w._trip_salt=home.salt
	w.party_visit=home.visit
	w._world_session=home.session
	w._world_rewards=home.rewards
	w._world_run_id=home.run
	w._build_refuge(home.act)
	w._snap_camera()
	w._transitioning=false
	home.clear()

func finish()->void:
	if _closing or not is_instance_valid(arena):return
	_closing=true
	_hold(false)
	arena._close_panels()
	stop()
	for ally in allies.values():
		if is_instance_valid(ally):ally.queue_free()
	if home.is_empty():
		for actor in actors.values():
			if not is_instance_valid(actor):continue
			scale_actor(actor,1)
			actor.party=null
			actor.target=arena.player
		if arena._world_session!=null:
			arena._world_session.party_level=0
			arena._world_session.party_size=1
	arena.party=null
	if not home.is_empty():_restore_home()
	arena._sync_menu_pause()
	arena.hud.notice.text="Partida privada · seguís con tu personaje."
	arena=null
	queue_free()

func _process(delta:float)->void:
	if _closing:return
	super._process(delta)
	if not is_instance_valid(arena) or recovering or _closing:return
	if peer==null:
		var saved:bool=arena.save_character()
		var w=arena
		finish()
		w.hud.notice.text="Fin de la conexión · seguís en tu mundo." if saved else "Fin de la conexión · no se pudo guardar. Volvé a intentar."
		return
	if me!=1 or heroes.size()<2:return
	var key:="%s/%s/%s/%s"%[arena.campaign._state.revision,arena.campaign.elites.bindings.size(),arena.waypoint_zones.size(),arena.settlement_transit.size()]
	if key==_story_key:return
	_story_key=key
	var data:=_journal()
	for id in heroes:
		if id!=1:_send(id,["journal",data])
