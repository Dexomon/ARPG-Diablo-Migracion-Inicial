extends "res://scripts/integration/world_v2_nested_activity.gd"
## Canonical RiftRun owns progress and deadline. No second objective/reward ledger.
const Run=preload("res://scripts/activities/rift_run.gd")
const Catalog=preload("res://scripts/activities/activity_catalog.gd")
const Generator=preload("res://scripts/dungeons/dungeon_generator.gd")
const DungeonPilot=preload("res://scripts/integration/world_v2_dungeon_pilot.gd")
const View=preload("res://scripts/world/dungeon_view.gd")
const Portal=preload("res://scripts/world/dungeon_portal.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Combat=preload("res://scripts/combat.gd")
const WAVE_CAP:=12
var _run:=Run.new()
var _view:View
var _portal:Portal
var _layout:Dictionary={}
var _context:Dictionary={}
var _profiles:Dictionary={}
var _slots:Array[Dictionary]=[]
var _boss_slot:Dictionary={}
var _actors:Dictionary={}
var _player:CharacterBody3D
var _wave:=0
var _elapsed:=0.0
var _terminal_cleaned:=false

func configure(context:Dictionary,player:CharacterBody3D,battle)->bool:
	if is_inside_tree() or _view!=null or not is_instance_valid(player) or not player.health.alive() or not battle.ready():return false
	var quote:=Catalog.entry_quote(context)
	if quote.is_empty() or context.activityType not in ["rift","extreme_rift"] or context.difficultyIndex>23 or context.tier>1:return false
	if context.level!=player.progression.snapshot().level or context.cls!=player.character_class:return false
	var layout:=Generator.generate(DungeonPilot.activity_for_level(context.level),context.seed,context.level,mini(3,int(context.difficultyIndex)))
	if layout.is_empty():return false
	var slots:Array[Dictionary]=[]
	var boss_slot:Dictionary={}
	var profiles:Dictionary={}
	for spawn in layout.spawns:
		var profile:Dictionary=battle.encounter(spawn.level,context.difficultyIndex,spawn.archetype)
		if profile.is_empty():return false
		profiles[spawn.id]=profile
		if spawn.boss:boss_slot=spawn
		else:slots.append(spawn)
	if slots.is_empty() or boss_slot.is_empty():return false
	var view:=View.new()
	if not view.configure(layout) or not _run.configure(context,quote.receiptId,0):
		view.free()
		return false
	_view=view
	_layout=layout
	_context=context.duplicate(true)
	_slots=slots
	_boss_slot=boss_slot
	_profiles=profiles
	_player=player
	return true

func _ready()->void:
	if _view==null:return
	add_child(_view)
	_portal=Portal.new()
	_portal.position=_view.position_for(_layout.exit)
	add_child(_portal)
	var mark:=Label3D.new()
	mark.text="Retorno · E (abandonar)"
	mark.position=entrance()+Vector3(0,1.2,0)
	mark.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	mark.font_size=26
	add_child(mark)
	_spawn_wave()

func _spawn(slot:Dictionary,id:String,guardian:bool)->bool:
	if not _run.register_spawn(id,slot.archetype,guardian):return false
	var actor:=Enemy.new()
	actor.boss=guardian
	actor.target=_player
	actor.encounter_profile=_profiles[slot.id].duplicate(true)
	actor.position=_view.position_for(slot)
	actor.path_provider=_view.next_waypoint
	actor.set_meta("rift_spawn_id",id)
	actor.defeated.connect(_defeat.bind(id))
	_actors[id]=actor
	_view.add_child(actor)
	return true

func _spawn_wave()->void:
	var state:=_run.snapshot()
	if state.state!="active" or not _actors.is_empty():return
	if state.guardianReady:
		if state.guardianId.is_empty():_spawn(_boss_slot,"guardian",true)
		return
	_wave+=1
	var count:=mini(WAVE_CAP,_slots.size())
	for i in range(count):
		var slot:Dictionary=_slots[(i+(_wave-1)*count)%_slots.size()]
		if not _spawn(slot,"wave/%d/%d"%[_wave,i],false):break

func _now()->int:return floori(_elapsed*1000.0)

func _defeat(actor:Node3D,id:String)->void:
	if _actors.get(id)!=actor:return
	_actors.erase(id)
	if not _run.record_defeat(id,_now()):return
	var profile:Dictionary=actor.encounter_profile
	var archetype:String=profile.archetype
	var event:Dictionary={"id":_context.runId+"/"+id,"archetype":archetype,"activityId":_context.activityType,"level":int(profile.level),"elite":archetype=="élite"}
	defeat_recorded.emit(event.duplicate(true))
	reward_confirmed.emit(event,profile.duplicate(true),int(_context.difficultyIndex))
	if _run.snapshot().state=="won":_portal.set_unlocked(true)

func advance(delta:float)->void:
	if not is_finite(delta) or delta<0 or _run.snapshot().is_empty():return
	var state:=_run.snapshot()
	if state.state=="active":
		_elapsed+=delta
		if not is_instance_valid(_player) or not _player.health.alive():_run.abandon(_now(),"player_defeated")
		else:_run.advance(_now())
		state=_run.snapshot()
	if state.state=="active":
		if _actors.is_empty():_spawn_wave()
	elif not _terminal_cleaned:
		_terminal_cleaned=true
		# A failed activity stops combat without inventing defeat receipts.
		for actor in _actors.values():
			if is_instance_valid(actor):
				_view.remove_child(actor)
				actor.queue_free()
		_actors.clear()

func entrance()->Vector3:return _view.position_for(_layout.entrance)
func exit_position()->Vector3:return _view.position_for(_layout.exit)
func interaction()->String:
	if not is_instance_valid(_player) or not _player.health.alive() or not is_instance_valid(_portal):return ""
	var s:=_run.snapshot()
	if _portal.in_reach(_player) and Combat.clear_path(_player,_portal):return "complete" if s.state=="won" else "locked"
	if _player.global_position.distance_squared_to(entrance())<=1.45*1.45:return "abandon"
	return ""

func finish(kind:String)->bool:
	if interaction()!=kind:return false
	if kind=="complete":return _run.snapshot().state=="won"
	if kind=="abandon":
		if _run.snapshot().state=="active":return _run.abandon(_now(),"abandon")
		return _run.snapshot().state=="failed"
	return false

func snapshot()->Dictionary:
	var s:=_run.snapshot()
	s["remaining"]=_actors.size()
	s["exitUnlocked"]=s.get("state","")=="won"
	s["rewardEnabled"]=false
	return s

func layout_snapshot()->Dictionary:return _layout.duplicate(true)
func cell_at(pos:Vector3)->Vector2i:return _view.cell_at(pos)
