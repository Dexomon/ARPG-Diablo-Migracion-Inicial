extends SceneTree
## Runs with or without --touch-controls. Disposable arena, no checkpoint IO.
const Pad = preload("res://scripts/integration_c/encargo_touch_input.gd")
var errors := 0
var game

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func _pad_cases() -> void:
	var pad := Pad.new()
	for bounds in [Rect2(0,0,1280,720),Rect2(21,8,960,540),Rect2(30,20,2300,1080)]:
		pad.layout(bounds)
		var keys := pad.buttons.keys()
		keys.append("move")
		for key in pad.buttons:
			check(pad.hit(pad.buttons[key].get_center(),keys)==key,"hit "+key)
		pad.begin(0,"move",pad.base,100)
		check(pad.axis.is_zero_approx(),"dead zone")
		pad.drag(0,pad.base+Vector2.RIGHT*pad.scale*50)
		check(pad.axis.x>0 and pad.axis.x<1 and not pad.sprint,"walk")
		pad.drag(0,pad.base+Vector2.RIGHT*pad.scale*130)
		check(pad.axis.is_equal_approx(Vector2.RIGHT) and pad.sprint,"sprint")
		for key in Pad.SKILLS:
			pad.begin(1,key,Vector2.ZERO,100)
			pad.begin(2,key,Vector2.ZERO,101)
			pad.finish(2,true)
			check(pad.held(key) and pad.held("move"),"ownership")
			pad.finish(1)
			check(pad.take(key,115) and not pad.take(key,116),"tap once "+key)
			check(pad.sprint,"second finger must preserve movement")
		pad.finish(0)
		check(pad.axis.is_zero_approx() and not pad.sprint,"release")
		pad.begin(2,"dodge",Vector2.ZERO,100)
		pad.finish(2,true)
		check(not pad.take("dodge",101),"cancel")
		pad.begin(2,"attack",Vector2.ZERO,100)
		pad.finish(2)
		check(not pad.take("attack",100+Pad.BUFFER_MS+1),"expiry")
		pad.begin(2,"heal",Vector2.ZERO,100)
		pad.reset()
		check(not pad.take("heal",101) and pad.contacts.is_empty(),"reset")

func _touch(index: int, point: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = down
	root.push_input(event,true)

func _tap(key: String) -> void:
	var center: Vector2 = game._touch.pad.buttons[key].get_center()
	_touch(1,center,true)
	_touch(1,center,false)

func _run() -> void:
	_pad_cases()
	game = load("res://scenes/refuge_start.tscn").instantiate()
	game.checkpoints_enabled = false
	if not game.TouchDeck.enabled():
		check(game._touch == null,"desktop starts without a pad")
		game._touch = game.TouchDeck.new()
	root.add_child(game)
	current_scene = game
	await physics_frame
	game.player.global_position = game.RefugeView.LOCATIONS.world+Vector3.UP*.1
	if game._touch==null or not game._start_region("f0",713):
		push_error("Failed to mount touch controls or start f0")
		quit(1)
		return
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	await process_frame
	var pad: Pad = game._touch.pad
	_touch(0,pad.base+Vector2.RIGHT*85*pad.scale,true)
	await physics_frame
	await physics_frame
	check(game.player.movement_input().x>0 and game.player.velocity.x>0,"joystick movement")
	game.player.abilities.resource = game.player.abilities.maximum
	check(game.player.skill_runtime.inspection(0).allowed,"initial slot available")
	_tap("skill_1")
	await physics_frame
	await physics_frame
	check(game.player.skill_timer>0 and pad.held("move"),"multitouch cast")
	check(pad.aim_until<0,"skill button must not aim")
	_tap("inventory")
	await process_frame
	await process_frame
	check(game.player.inventory_open and pad.contacts.is_empty(),"modal reset")
	_tap("back")
	await process_frame
	await process_frame
	check(not game.player.inventory_open and not paused,"resume")
	_touch(0,pad.base+Vector2.RIGHT*95*pad.scale,true)
	_touch(1,pad.buttons.attack.get_center(),true)
	check(pad.held("move") and pad.held("attack"),"simultaneous hold")
	game._touch.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(pad.contacts.is_empty() and pad.axis.is_zero_approx() and not pad.take("attack"),"focus release")
	_touch(0,pad.base+Vector2.RIGHT*95*pad.scale,true)
	paused = true
	await process_frame
	await process_frame
	check(pad.contacts.is_empty() and not pad.sprint,"external pause releases stick")
	paused = false
	game.queue_free()
	await process_frame
	print("Touch controls failures: ",errors)
	quit(1 if errors else 0)
