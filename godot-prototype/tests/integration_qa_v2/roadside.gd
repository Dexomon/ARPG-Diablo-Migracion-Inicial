extends SceneTree
## Run after importing the assembled project. No player data or saves.
const Road = preload("res://scripts/roadside_c/encounters.gd")
const Plan = preload("res://scripts/roadside_c/planner.gd")
const Stories = preload("res://scripts/roadside_c/events.gd")
const Dialogue = preload("res://scripts/roadside_c/dialogue.gd")
var _failures := 0
var _checks := 0
var _defeated := {}
var _observed := {}

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	_checks += 1
	if ok: return
	_failures += 1
	push_error(detail)

func _layout(zone: String) -> Dictionary:
	var rows := []
	for y in 15:
		var tiles := []
		for x in 19:
			# A closed pocket at (16, 7) must never receive a traveler or target.
			tiles.append(int(x==0 or x==18 or y==0 or y==14 or (x==14 and y!=4) or
				(Vector2i(x,y).distance_squared_to(Vector2i(16,7))==1)))
		rows.append(tiles)
	return {"zoneId":zone,"seed":42,"width":19,"height":15,"entrance":{"x":2,"y":10},
		"tiles":rows,"props":[{"x":8,"y":6}],"spawns":[],"gates":[{"x":2,"y":12}]}

func _members(zone: String, v2: bool) -> Array:
	var prefix := ("pack-v2/"+zone+"/1/") if v2 else ("spawn/"+zone+"/roam/001/")
	return [{"id":prefix+"0","x":8,"y":1,"archetype":"normal","familyKey":"goblin"},
		{"id":prefix+"1","x":9,"y":1,"archetype":"normal","familyKey":"goblin"},
		{"id":prefix+"2","x":10,"y":1,"archetype":"normal","eventKind":"ambush"}]

func _left(ids: Array) -> int:
	var count := 0
	for id in ids:
		if not _defeated.has(id): count += 1
	return count

func _play(layout: Dictionary, members: Array, salt: int, kind: String, hero: Node3D) -> void:
	var road := Road.new()
	var before := layout.duplicate(true)
	var journal := {}
	_defeated.clear()
	root.add_child(road)
	road.setup(layout,6.0,1.7,{}, {},members,{},salt)
	road.bind_session(hero,journal,_left)
	_check(layout==before and road.find_children("*","CollisionObject3D",true,false).is_empty(),"layout and colliders")
	_check(road._guests.size()==road._stops.size()*2 and not road._guests.is_empty(),"two neutral speakers per tent")
	for guest in road._guests:
		hero.position = guest.npc.position
		var chat := road.interact()
		_check(chat.get("phase")=="camp" and chat.get("speaker")==guest.chat.speaker,"nearest conversational partner")
		_check(not chat.has("confirm") and journal.is_empty() and not road.choose(0,"new"),"neutral visit cannot accept a request")
		var talks := Dialogue.new()
		root.add_child(talks)
		talks.configure(chat)
		talks.free()
	for offer in road._offers:
		if offer.story[2]!=kind: continue
		_observed[kind] = true
		hero.position = offer.npc.position
		var ask := road.interact()
		_check(ask.get("phase")=="new" and journal.is_empty(),"conversation without implicit acceptance")
		if not ask.has("confirm"): break
		var dialog := Dialogue.new()
		root.add_child(dialog)
		dialog.configure(ask)
		dialog.toggle()
		_check(dialog.panel.visible and journal.is_empty(),"opening a panel is not acceptance")
		dialog.toggle()
		dialog.queue_free()
		hero.position = Vector3(1000,0,1000)
		_check(not ask.confirm.call(),"reject remote confirmation")
		hero.position = offer.npc.position
		_check(ask.confirm.call() and not ask.confirm.call(),"accept once")
		_check(road.interact().phase=="active" and not road._route.is_empty(),"guide to objective")
		if kind=="guardia":
			_check(offer.guards==[members[0].id,members[1].id],"real group without ambient event")
			_defeated[members[0].id] = true
			road._process(.6)
			_check(road.interact().phase=="active","one survivor")
			_defeated[members[1].id] = true
			road._process(.6)
		else:
			hero.position = road._at(offer.goal)
			_check(road.interact().has("message") and road.interact().is_empty(),"single interaction")
			hero.position = offer.npc.position
		var delivery := road.interact()
		_check(delivery.phase=="return" and delivery.confirm.call(),"return to speaker")
		_check(road.interact().phase=="done" and not delivery.confirm.call(),"one conclusion")
		var revisit := Road.new()
		root.add_child(revisit)
		revisit.setup(layout,6.0,1.7,{}, {},members,{},salt)
		revisit.bind_session(hero,journal,_left)
		_check(revisit.interact().get("phase")=="done","revisit during the trip")
		revisit.free()
		break
	road.free()

func _run() -> void:
	var hero := Node3D.new()
	root.add_child(hero)
	var found := {}
	for zone in Stories.STORIES:
		var layout := _layout(zone)
		for salt in range(32):
			var members := _members(zone,salt%2==0)
			var expected := members.duplicate(true)
			var result := Plan.plan(layout,members,{}, {},{},salt)
			_check(result == Plan.plan(layout,members,{}, {},{},salt) and expected==members,"repeatability")
			var changed := members.duplicate(true)
			changed.append({"id":"summon/test","summonedBy":members[0].id,"x":4,"y":8,"archetype":"normal"})
			_check(result==Plan.plan(layout,changed,{}, {},{},salt),"late summons preserve requests")
			_check(result.neutral.size()>=1 and result.neutral.size() <= (2 if zone.begins_with("f") else 1),"neutral count")
			for stop in result.neutral:
				_check(result.marks.has(stop.home) and stop.home!=Vector2i(16,7),"reserved reachable camp")
				_check(stop.profiles[0][13]!=stop.profiles[1][13],"different coats around fire")
				for member in members:
					var delta: Vector2i = stop.home - Vector2i(member.x,member.y)
					_check(maxi(absi(delta.x),absi(delta.y))>1,"no hostile in adjacent cell")
			_check(result.offers.size()==2,"two visitors in an open map")
			if result.offers.size()==2:
				_check(result.offers[0].profile[13]!=result.offers[1].profile[13],"different clothing")
			for offer in result.offers:
				found[offer.story[0]] = true
				var kind: String = offer.story[2]
				_check(offer.home!=Vector2i(16,7) and offer.goal!=Vector2i(16,7),"inaccessible pocket")
				if not _observed.has(kind): _play(layout,members,salt,kind,hero)
		var isolated := Plan.plan(layout,[],{}, {})
		var reserved := Plan.flood(layout,Vector2i(2,10))
		_check(Plan.plan(layout,[],{},reserved).neutral.is_empty(),"no free ground, no camp")
		for offer in isolated.offers:
			_check(offer.story[2]!="guardia","no invented guard")
	_check(found.size()==105 and _observed.size()==7,"all authored stories and action types")
	hero.free()
	await process_frame
	print("ROADSIDE ",_checks-_failures,"/",_checks," stories ",found.size()," actions ",_observed.size())
	quit(int(_failures>0))
