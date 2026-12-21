extends SceneTree
const Village = preload("res://scripts/integration_c/encargo_villages.gd")

func _initialize() -> void:
	var visitor := CharacterBody3D.new()
	root.add_child(visitor)
	for key in Village.PLACES:
		var scene := Village.new()
		root.add_child(scene)
		scene.build(key,visitor)
		visitor.position = Village.EXIT
		if scene.contact()!=-2 or scene._people.size()<14:
			quit(1)
			return
		for person in scene._people:
			if person.speaker>=0:
				visitor.position = person.actor.position
				if scene.contact()!=person.speaker:
					quit(1)
					return
		scene.free()
	visitor.free()
	quit(0)
