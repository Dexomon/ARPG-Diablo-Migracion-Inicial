extends SceneTree
const Journal = preload("res://scripts/quests/journal.gd")
const NPC = preload("res://scripts/quests/npc.gd")
var total := 0
var failures := 0
func verify(ok: bool, name: String) -> void:
	total += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + name)
	else:
		print("PASS: " + name)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var j = Journal.new()
	verify(j.start("arena_training") and not j.start("arena_training"), "quest start once")
	verify(not j.start("invalid"), "unknown quest")
	verify(j.record("early", "npc_talk", "training_keeper") == 0, "out of order event")
	verify(j.record("kill1", "enemy_defeated", "skeleton") == 1, "kill credited")
	verify(j.record("kill1", "enemy_defeated", "skeleton") == 0, "duplicate event rejected")
	j.record("kill2", "enemy_defeated", "skeleton")
	j.record("kill3", "enemy_defeated", "skeleton")
	verify(j.snapshot("arena_training").index == 1, "objective advances")
	j.record("boss", "enemy_defeated", "skeleton_king")
	verify(j.snapshot("arena_training").index == 2, "boss objective")
	j.record("talk", "npc_talk", "training_keeper")
	verify(j.snapshot("arena_training").completed, "completed")
	verify(j.record("late", "npc_talk", "training_keeper") == 0, "completion only once")
	var scene = load("res://scenes/arena.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	for enemy in get_nodes_in_group("enemies"):
		enemy.receive_hit(1000)
	verify(scene.journal.snapshot("arena_training").index == 1, "arena kills update journal")
	for enemy in get_nodes_in_group("enemies"):
		if enemy.boss:
			enemy.receive_hit(1000)
	verify(scene.journal.snapshot("arena_training").index == 2, "arena boss updates journal")
	var npc = null
	for obj in get_nodes_in_group("interactables"):
		if obj is NPC:
			npc = obj
	verify(npc != null and not npc.interact(scene.inventory, Vector3(100,0,0)), "NPC distance")
	scene.player.global_position = npc.global_position + Vector3(0,0.1,0)
	verify(scene._interact() and scene.journal.snapshot("arena_training").completed, "NPC completes quest through interaction")
	verify(scene._interact() and scene.session.gold == 105, "dialogue repeats no new reward")
	print("QUEST_SMOKE: ", total-failures, "/", total)
	quit(1 if failures else 0)
