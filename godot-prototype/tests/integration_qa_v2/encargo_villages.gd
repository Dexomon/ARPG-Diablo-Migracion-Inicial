extends SceneTree
const Village = preload("res://scripts/integration_c/encargo_villages.gd")

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var visitor := CharacterBody3D.new()
	root.add_child(visitor)
	var residents := {}
	var dialogue := Village.Dialogue.new()
	root.add_child(dialogue)
	for key in Village.PLACES:
		var scene := Village.new()
		root.add_child(scene)
		scene.build(key,visitor)
		visitor.position = Village.EXIT
		if scene.roads().split("\n").size()!=4 or scene.history().is_empty():
			quit(1)
			return
		if scene.contact()!=-2 or scene._people.size()<14:
			quit(1)
			return
		for person in scene._people:
			if person.speaker>=0:
				visitor.position = person.actor.position
				var token: String = person.actor.get_meta("resident_id")
				if key.begins_with("f") and token!="village/%s/%d"%[key.right(1),person.speaker]:
					quit(1)
					return
				residents[token] = true
				dialogue.prepare(scene.caption(),scene.line(person.speaker),scene.history(),scene.roads())
				if scene.contact()!=person.speaker:
					quit(1)
					return
		scene.free()
	dialogue.free()
	visitor.free()
	quit(0 if residents.size()==100 and Village.PLACES.size()==25 else 1)
