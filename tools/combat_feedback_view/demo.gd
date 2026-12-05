extends SceneTree
const V=preload("res://scripts/combat_feedback_view/feedback_view.gd")
const M=preload("res://scripts/combat_feedback_view/skill_visual_map.gd")
const C=preload("res://scripts/combat_feedback_view/clip_adapter.gd")
func find_player(node:Node)->AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found:=find_player(child)
		if found!=null: return found
	return null
func _initialize()->void: call_deferred("run")
func run()->void:
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,18,15)
	camera.look_at(Vector3.ZERO)
	camera.current=true
	var light:=DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees=Vector3(-65,-25,0)
	var floor_mesh:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(26,18)
	floor_mesh.mesh=plane
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(.13,.15,.17)
	floor_mesh.material_override=mat
	stage.add_child(floor_mesh)
	var view:=V.new()
	stage.add_child(view)
	# Presentation fixtures only, no combat or damage.
	var clips:Array[AnimationPlayer]=[]
	for i in range(7):
		var x:float=(i-3)*3.0
		var actor:Node3D=load("res://assets/edran_creatures/class-"+M.CLASSES[i]+".gltf").instantiate()
		actor.position=Vector3(x,0,-3)
		stage.add_child(actor)
		clips.append(find_player(actor))
		var label:=Label3D.new()
		label.text=M.CLASSES[i]
		label.position=Vector3(x,2.1,-3)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		stage.add_child(label)
		for j in range(3):
			var mob:=MeshInstance3D.new()
			mob.mesh=SphereMesh.new()
			mob.scale=Vector3.ONE*.45
			mob.position=Vector3(x+(j-1)*.7,.3,1.5)
			stage.add_child(mob)
	var t:=0
	for kind in V.KINDS:
		for i in range(7):
			var skill:Dictionary=M.Catalog.list_for_class(M.CLASSES[i])[0]
			C.present(clips[i],kind)
			view.consume({"id":kind+str(i),"kind":kind,"nowMs":t,"position":Vector3((i-3)*3,0,-1),"direction":Vector3.BACK,"radius":1.2,"durationMs":700,"element":V.COLORS.keys()[i],"skillId":skill.id})
		print("Fixture ",kind," (7 clases)")
		for j in range(8):
			await create_timer(.1).timeout
			t+=100
			view.advance(t)
	view.clear()
	stage.queue_free()
	await process_frame
	quit()
