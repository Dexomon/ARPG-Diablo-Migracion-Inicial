extends Node3D
const Dialogue = preload("res://scripts/quests/dialogue.gd")
var journal
var interaction_serial := 0
var last_line := ""
var caption: Label3D

func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#637d9f")
	mesh.material_override = mat
	mesh.position.y = 0.9
	add_child(mesh)
	caption = Label3D.new()
	caption.text = "Instructor · E"
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.position.y = 2.1
	add_child(caption)
	add_to_group("interactables")

func available() -> bool:
	return true

func interact(_inventory, actor_position: Vector3) -> bool:
	if journal == null or global_position.distance_to(actor_position) > 2.0:
		return false
	var response := Dialogue.training_keeper(journal)
	last_line = response.line
	if response.intent == "report":
		interaction_serial += 1
		journal.record("training_keeper:%d" % interaction_serial, "npc_talk", "training_keeper")
	caption.text = last_line
	return true
