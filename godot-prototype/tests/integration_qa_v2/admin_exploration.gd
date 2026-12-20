extends SceneTree
## Run on the assembled distribution with disposable user data.
const Trial = preload("res://scenes/admin_exploration.tscn")
var failures := 0

func check(ok: bool, caption: String) -> void:
	if not ok:
		push_error(caption)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = Trial.instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	var picker = game._menu.admin_maps
	check(game.admin_exploration and not game._checkpoint_allowed,"temporary only")
	var seen := {}
	for i in picker.act.item_count:
		picker.act.select(i)
		picker._choose_act(i)
		for j in picker.destination.item_count:
			picker.destination.select(j)
			picker._minimum(j)
			var request: Dictionary = picker.request()
			seen[request.zone] = true
			check(request.level>=i*14+1 and request.level<=70,"legal level")
	check(seen.size()==40,"35 maps plus five hubs")
	picker.act.select(0)
	picker._choose_act(0)
	picker.level.value = 12
	await process_frame
	var first: Dictionary = picker.request()
	check(first.level == 12,"selected level 12: "+str(first))
	game._embark(0,first.zone)
	await process_frame
	check(game._started and game._rewards.inventory.level==12,"start in first hub: started=%s inventory=%s request=%s" % [game._started,game._rewards.inventory.level if is_instance_valid(game._rewards) else -1,first])
	if game._started:
		check(game.Menu.AdminMaps.raise_level(game._actor.progression,70),"raise to 70")
		check(game._journey.access_snapshot().accessible.size()==40,"all travel unlocked")
		check(not game.Menu.AdminMaps.raise_level(game._actor.progression,70),"no repeated grant")
		check(not game._checkpoint_can_save() and not game._checkpoint_can_resume(),"no save or restore")
	game.queue_free()
	await process_frame
	quit(int(failures>0))
