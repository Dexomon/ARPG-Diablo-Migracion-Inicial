extends SceneTree
## Run ONLY on a disposable copy with the monje GLTF omitted and clean imports.
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const F=preload("res://tests/character_lobby/fixtures.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var view:=Lobby.instantiate()
	var m:=F.model(1,0)
	m.characters[0].classId="monje"
	var checks:Array[bool]=[not ResourceLoader.exists("res://assets/edran_creatures/class-monje.gltf"),view.configure(m)]
	root.add_child(view)
	await process_frame
	await process_frame
	var state:Dictionary=view.inspection()
	checks.append(state.stage.models==0)
	var occupied:Array=state.stage.slots.filter(func(s):return not s.id.is_empty())
	checks.append(occupied.size()==1 and occupied[0].fallback and occupied[0].idle.is_empty())
	checks.append(occupied.size()==1 and view._stage.pick_at(occupied[0].center)==m.selectedId)
	view.set_list_only(true)
	await process_frame
	checks.append(view.inspection().listOnly and view.inspection().stage.is_empty())
	checks.append(view._fallback_portrait.texture is Texture2D)
	var create:=F.creation(2,0,-1)
	checks.append(view.refresh(create))
	view.set_list_only(false)
	checks.append(view._creation.choose_class("monje"))
	await process_frame
	await process_frame
	var created:Dictionary=view.inspection()
	# Legacy monk falls back above. New characters use the independent wardrobe kit.
	checks.append(created.stage.slots.size()==1 and not created.stage.slots[0].fallback and created.stage.models==1)
	checks.append(created.stage.slots[0].idle=="edran_c/idle" and view.rotate_preview(45))
	checks.append(view._creation.set_draft_name("Fixture") and view.review_creation())
	checks.append(created.creation.classId=="monje")
	view.queue_free()
	await process_frame
	var passed:=checks.count(true)
	print("LOBBY_MISSING_MODEL ",passed,"/",checks.size())
	quit(0 if passed==checks.size() else 1)
