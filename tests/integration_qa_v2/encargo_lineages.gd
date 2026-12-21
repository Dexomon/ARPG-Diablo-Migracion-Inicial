extends SceneTree
## Run in the assembled game after GLB import. Never opens a player profile.
const Village = preload("res://scripts/integration_c/encargo_villages.gd")
const People = preload("res://scripts/integration_c/encargo_lineages.gd")
const Actor = preload("res://scripts/integration_c/encargo_citizen.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	for key in People.LOOKS:
		for variant_index in 2:
			var actor := Actor.new()
			root.add_child(actor)
			var outfit := Roster.resident(rng)
			var original := outfit.duplicate()
			actor.dress_local(outfit,key,variant_index)
			check(outfit==original,"Outfit mutation")
			check(not actor.is_in_group("enemies"),"Civilian entered combat")
			var has_head: bool = key=="human"
			for mesh in actor.find_children("*","MeshInstance3D",true,false):
				check(mesh.mesh!=null and mesh.material_override!=null,"Missing mesh or material")
				if mesh.name==key+"Head" or mesh.name==key+"Plain":
					has_head = true
			check(has_head,"Missing head "+str(key))
			actor.walking = 1.4 if key!="tharun" else 0.0
			actor.speaking = true
			for step in 18:
				actor._pose(.04)
			check(actor._head.global_transform.is_finite(),"Nonfinite head transform")
			if key=="tharun":
				check(is_equal_approx(actor.scale.y,3.0) and is_instance_valid(actor._staff),"Garo scale or tool")
			if key in ["drakhen","mavari","zareth"]:
				check(is_instance_valid(actor._tail) and absf(actor._tail.rotation.y)>.001,"Tail movement")
			actor.free()
	var visitor := CharacterBody3D.new()
	root.add_child(visitor)
	var speakers := {}
	var species := {}
	for zone in Village.PLACES:
		var village := Village.new()
		root.add_child(village)
		village.build(zone,visitor)
		for row in village._people:
			var id: String = row.actor.get_meta("lineage")
			if row.speaker<0:
				check(id!="tharun","Giant assigned to small pedestrian path")
				continue
			var token: String = row.actor.get_meta("resident_id")
			check(not speakers.has(token),"Duplicate ID")
			speakers[token] = id
			species[id] = true
			visitor.position = row.actor.position
			check(village.contact()==row.speaker,"Contact "+token)
			var speech := village.line(row.speaker)
			check(speech[2]==People.LOOKS[id].name and speech[3]==People.NOTES[id],"Dialogue "+token)
		village.free()
	visitor.free()
	check(speakers.size()==100 and species.size()==18,"Coverage")
	print("Lineage checks, failures ",failures)
	quit(1 if failures else 0)
