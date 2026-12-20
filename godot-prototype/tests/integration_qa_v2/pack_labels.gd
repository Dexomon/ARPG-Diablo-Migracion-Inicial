extends SceneTree
const Labels = preload("res://scripts/bestiary_c/pack_labels.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
var failures := 0

func check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)

func _initialize() -> void:
	call_deferred("exercise")

func exercise() -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.current = true
	camera.position = Vector3(0,7,14)
	camera.look_at(Vector3.UP)
	var readout := Labels.new()
	for count in [12,24,32]:
		var zone := Node3D.new()
		root.add_child(zone)
		var actors: Array[Node3D] = []
		for i in count:
			var mob := Enemy.new()
			var key := "forest-archer" if i%2 else "forest-goblin"
			mob.creature_content = Creatures.get_creature(key).duplicate(true)
			mob.creature_content.creatureId = key
			mob.creature_content.archetype = "élite"
			mob.elite_affixes = {"base":"armored","vampiric":i%3==0}
			mob.set_meta("region_spawn_id","pack/%d/%d"%[i%4,i])
			mob.position = Vector3((i%4)*.2,0,floori(i/4.0)*.1)
			zone.add_child(mob)
			mob.set_physics_process(false)
			actors.append(mob)
		for focus in [actors.front(),actors.back()]:
			var pose: Transform3D = focus.transform
			var hp: int = focus.health.current
			readout.update(zone,camera,focus,.11)
			check(focus._affix_label.visible,"selected affix omitted")
			check(focus.transform==pose and focus.health.current==hp,"actor changed")
			var total := 0
			for actor in actors:
				if actor._affix_label.visible:
					total += 1
			check(total>0 and total<=10,"optional labels not bounded")
		var gone := actors[0]
		gone.health.damage(gone.health.maximum)
		readout.update(zone,camera,null,.11)
		check(not gone._affix_label.visible,"dead actor relabelled")
		zone.free()
		check(get_nodes_in_group(Labels.GROUP).is_empty(),"group leak")
	quit(1 if failures else 0)
