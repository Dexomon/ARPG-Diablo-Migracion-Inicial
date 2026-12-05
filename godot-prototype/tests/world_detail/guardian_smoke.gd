extends SceneTree
const Enemy = preload("res://scripts/enemy.gd")
var checks := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	checks+=1
	if not ok: failures+=1; push_error("FAIL: "+label)
	else: print("PASS: "+label)
func _initialize() -> void: call_deferred("_run")
func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D: return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null: return found
	return null
func _run() -> void:
	var mob := Enemy.new()
	mob.creature_content={"creatureId":"frost-golem","modelKey":"placeholder","patternId":"wide-sweep","tint":"#8898A0","archetype":"normal","level":29}
	root.add_child(mob)
	mob.set_physics_process(false)
	verify(not mob.visual.fallback.visible and mob.visual.model != null,"actual frost golem uses upgraded model")
	if not is_instance_valid(mob.visual.model): quit(1);return
	var rig := _find_skeleton(mob.visual.model)
	verify(rig!=null and rig.get_bone_count()==11,"real 11-bone skeleton")
	var player: AnimationPlayer = mob.visual.animation_player
	verify(player!=null,"animation player imported")
	if player==null or rig==null: quit(1); return
	for name in ["idle","walk","attack","defeat","dodge"]:
		mob.visual.play(name,true)
		verify(mob.visual.current_clip==name and str(player.current_animation).ends_with("_"+name),"real "+name+" clip")
	mob.visual.play("attack",true)
	player.advance(.01)
	var index := rig.find_bone("upperR")
	verify(index>=0,"actual articulated upper arm")
	var first := rig.get_bone_pose_rotation(index)
	player.advance(.45)
	verify(first.angle_to(rig.get_bone_pose_rotation(index))>.05,"arm changes pose during attack")
	verify(mob.attack_spec.shape=="arc" and mob.health.maximum==56,"canonical reach/health not replaced by art")
	mob.free()
	print("GUARDIAN_DETAIL: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
