extends SceneTree
const Audit=preload("res://scripts/presentation_v2/lifecycle_actual_release/lifecycle_audit.gd")
class Scope:
	extends Node
	signal defeat_recorded
	signal reward_confirmed
	func inspection()->Dictionary:return {"balanced":true}
class Pool:
	extends RefCounted
	var count:=0
	func inspection()->Dictionary:return {"voices":count,"active":count}
class Feedback:
	extends RefCounted
	var sfx:=Pool.new()
	var effects:=Pool.new()
class HUD:
	extends Node
	var foe:={}
	var warning:={}
	var station:={}
	var objective:={}
class Host:
	extends Node
	var _view:Node
	var _population:Node
	var _dungeon:Node
	var _dungeon_map:Control
	var _hub_art:Node
	var _map:Control
	var _rift_progress:Control
	var _display:=HUD.new()
	var _feedback:=Feedback.new()
	func _record_contract_defeat()->void:pass
	func _record_reward()->void:pass
	func _other_observer()->void:pass
	func region()->void:
		_view=Node.new()
		add_child(_view)
		_population=Scope.new()
		_view.add_child(_population)
		_population.defeat_recorded.connect(_record_contract_defeat)
		_population.reward_confirmed.connect(_record_reward)
		_population.defeat_recorded.connect(_other_observer)
		_map.show()
		_rift_progress.hide()
	func nested()->void:
		_view.queue_free()
		_view=null
		_population=null
		_dungeon=Scope.new()
		add_child(_dungeon)
		_dungeon.defeat_recorded.connect(_record_contract_defeat)
		_dungeon.reward_confirmed.connect(_record_reward)
		_dungeon.defeat_recorded.connect(_other_observer)
		_dungeon_map=Control.new()
		add_child(_dungeon_map)
		_map.hide()
	func leave()->void:
		_dungeon.queue_free()
		_dungeon_map.queue_free()
		_dungeon=null
		_dungeon_map=null
		region()
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var game:=Host.new()
	root.add_child(game)
	game.add_child(game._display)
	game._map=Control.new()
	game.add_child(game._map)
	game._rift_progress=Control.new()
	game.add_child(game._rift_progress)
	game.region()
	check(Audit.inspect(game,"hub").issues.is_empty(),"actual API shape region")
	for scope in ["dungeon","rift","dungeon","rift","dungeon"]:
		var previous:=Audit.snapshot(game)
		game.nested()
		var refs:=Audit.retired(previous,Audit.snapshot(game))
		check(Audit.unreleased(refs)==2,"deferred not immediately freed")
		await process_frame
		await process_frame
		check(Audit.unreleased(refs)==0,"retired region objects")
		check(Audit.inspect(game,scope).issues.is_empty(),"nested with second C observer")
		previous=Audit.snapshot(game)
		game.leave()
		refs=Audit.retired(previous,Audit.snapshot(game))
		await process_frame
		await process_frame
		check(Audit.unreleased(refs)==0 and Audit.inspect(game,"field").issues.is_empty(),"retired nested objects")
	game._display.warning={"source":"stale"}
	game._feedback.sfx.count=1
	check(Audit.stage_reset(game).issues.size()==2,"stale HUD/audio")
	game._display.warning.clear()
	game._feedback.sfx.count=0
	check(Audit.stage_reset(game).issues.is_empty() and Audit.stage_reset(game).unknown.is_empty(),"clean")
	game._population.defeat_recorded.disconnect(game._record_contract_defeat)
	check("defeat receiver cardinality" in Audit.inspect(game,"field").issues,"missing exact receiver")
	game.free()
	print("GODOT-171D: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
