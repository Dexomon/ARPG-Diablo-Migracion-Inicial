extends "res://scripts/integration/world_v2_nested_activity.gd"
## Disposable nested dungeon. Existing DungeonBridge/Run own canonical layout,
## profiles and completion. No loot, XP, persistent receipts or campaign unlocks.
const Bridge=preload("res://scripts/integration/dungeon_scene_bridge.gd")
const View=preload("res://scripts/world/dungeon_view.gd")
const Portal=preload("res://scripts/world/dungeon_portal.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Combat=preload("res://scripts/combat.gd")
var _view:View
var _portal:Portal
var _run
var _layout:Dictionary={}
var _profiles:Dictionary={}
var _combat_difficulty:=0
var _player:CharacterBody3D
var _actors:Dictionary={}
var _entered:=false

static func activity_for_level(level:int)->String:
	return "" if level<1 or level>70 else ("caverns" if level>=20 else ("ruins" if level>=10 else "crypt"))

func configure(seed:int,level:int,difficulty:int,run_id:String,player:CharacterBody3D,battle,combat_index:int=-1)->bool:
	if is_inside_tree() or _view!=null or not is_instance_valid(player) or not player.health.alive():return false
	var combat:=difficulty if combat_index==-1 else combat_index
	if combat<0 or combat>23 or (combat>3 and (player.progression.snapshot().level!=70 or difficulty!=3)):return false
	var prepared:=Bridge.prepare(activity_for_level(level),seed,level,difficulty,run_id,battle)
	if prepared.is_empty():return false
	var view:=View.new()
	if not view.configure(prepared.layout):
		view.free()
		return false
	_view=view
	_layout=prepared.layout
	_profiles=prepared.profiles
	_combat_difficulty=combat
	if combat!=difficulty:
		for spawn in _layout.spawns:
			var profile:Dictionary=battle.encounter(spawn.level,combat,spawn.archetype)
			if profile.is_empty() or profile.get("difficultyIndex")!=combat:
				view.free()
				_view=null
				return false
			_profiles[spawn.id]=profile
	_run=prepared.run
	_player=player
	return true

func _ready()->void:
	if _view==null:return
	add_child(_view)
	for spawn in _layout.spawns:
		var actor:=Enemy.new()
		actor.boss=spawn.boss
		actor.encounter_profile=_profiles[spawn.id].duplicate(true)
		actor.target=_player
		actor.position=_view.position_for(spawn)
		actor.path_provider=_view.next_waypoint
		actor.set_meta("dungeon_spawn_id",spawn.id)
		actor.defeated.connect(_defeat.bind(spawn.id))
		_actors[spawn.id]=actor
		_view.add_child(actor)
	_portal=Portal.new()
	_portal.position=_view.position_for(_layout.exit)
	add_child(_portal)
	var marker:=Label3D.new()
	marker.text="Retorno · E (abandonar)"
	marker.position=entrance()+Vector3(0,1.2,0)
	marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marker.font_size=26
	add_child(marker)
	_entered=true

func _defeat(actor:Node3D,id:String)->void:
	if _actors.get(id)!=actor or not _run.record_defeat(id):return
	_actors.erase(id)
	var profile:Dictionary=actor.encounter_profile
	var archetype:String=profile.archetype
	var event:Dictionary={"id":str(_run.snapshot().runId)+"/"+id,"archetype":archetype,"activityId":_layout.activityId,"level":int(profile.level),"elite":archetype=="élite"}
	defeat_recorded.emit(event.duplicate(true))
	reward_confirmed.emit(event,profile.duplicate(true),_combat_difficulty)
	if _run.can_exit():_portal.set_unlocked(true)

func entrance()->Vector3:
	return _view.position_for(_layout.entrance) if is_instance_valid(_view) else Vector3.ZERO

func exit_position()->Vector3:
	return _view.position_for(_layout.exit) if is_instance_valid(_view) else Vector3.ZERO

func interaction()->String:
	if not _entered or not is_instance_valid(_player) or not _player.health.alive():return ""
	if _portal.in_reach(_player) and Combat.clear_path(_player,_portal):
		return "complete" if _run.can_exit() else "locked"
	if _player.global_position.distance_squared_to(entrance())<=1.45*1.45:return "abandon"
	return ""

func finish(kind:String)->bool:
	if interaction()!=kind:return false
	if kind=="complete":return _run.complete()
	return kind=="abandon"

func snapshot()->Dictionary:
	if _run==null:return {}
	var out:Dictionary=_run.snapshot()
	out["remaining"]=_actors.size()
	out["rewardEnabled"]=false
	return out

func layout_snapshot()->Dictionary:return _layout.duplicate(true)
func cell_at(pos:Vector3)->Vector2i:return _view.cell_at(pos)
