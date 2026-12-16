extends SceneTree
## Rendering contract for the assembled project. Does not require a save.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Specs = preload("res://scripts/skill_execution_core/execution_spec.gd")
const Stage = preload("res://scripts/expeditions_c/skills/stage.gd")
const CONTEXT := {"origin":Vector3.ZERO,"aim":Vector3.RIGHT}
var errors := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: return
	errors+=1
	push_error(label)

func _run() -> void:
	var painter := Stage.new()
	root.add_child(painter)
	var total := 0
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		for skill in Catalog.list_for_class(cls):
			for rune in range(-1,5):
				var plan := Specs.compose(skill.id,rune)
				var tag := "%s/%d"%[skill.id,rune]
				painter.begin(plan,CONTEXT)
				if painter.style.is_empty():
					check(false,tag+" missing art")
					continue
				check(painter.style.id==skill.id and painter.style.rune==rune,tag)
				painter.pulse("burst",Vector3.ZERO,2,.49)
				painter.time+=.19
				painter.paint(Vector3.ZERO,false,false,false,false)
				check(painter.visible and painter.used>0 and painter.used<Stage.LIMIT,tag+" invisible or clipped")
				check(painter.multimesh.visible_instance_count==painter.used,tag+" stale count")
				# Exercise shapes even when a given skill only uses them via a rune.
				painter.start_frame()
				painter.bloom(painter.style,Vector3.ZERO,2.5,.45,painter.style.form)
				var motif := painter.used
				painter.figure(painter.style.figure,Vector3.ZERO,Vector3.RIGHT,.5,.13)
				check(motif>0 and painter.used>motif,tag+" shape")
				painter.start_frame()
				painter.contact(painter.style,Vector3.ZERO,.55,.45)
				check(painter.used>0,tag+" contact")
				if plan.kind=="beam":
					painter.start_frame()
					painter.beam(painter.style,Vector3.ZERO,Vector3.RIGHT*4,.42)
					check(painter.used>2,tag+" beam")
				painter.time+=1.1
				painter.paint(Vector3.ZERO,false,false,false,false)
				check(not painter.visible and painter.used==0,tag+" stale particles")
				total+=1
	check(total==840,"catalog coverage")
	painter.begin(Specs.compose("paladin/0"),CONTEXT)
	var node := Node3D.new()
	root.add_child(node)
	painter.bind_anchor(node,"flight",.11,Vector3.RIGHT,0)
	painter.begin(Specs.compose("arcanista/2"),CONTEXT)
	painter.aura("shield")
	painter.resume_anchor(node)
	painter.shield_contact(Vector3.ZERO,true)
	check(painter._pulses.back().look.id=="arcanista/2","shield borrowed projectile art")
	check(painter.style.id=="paladin/0","shield changed projectile art")
	for effect in ["blocked","critical","restore","fire","poison","wall"]:
		painter.pulse(effect,Vector3.ZERO,.52,.34)
	for link in ["displace","drain","chain","spread","blink"]:
		painter.link(link,Vector3.ZERO,Vector3.RIGHT)
	for i in 20:
		var target := Vector3(i*.2,.6,0)
		node.global_position=target
		painter.time+=.04
		painter.paint(Vector3.ZERO,true,false,false,false)
		check(node.global_position==target,"tracer moved simulation anchor")
	check(painter._moving[0].tail.size()==7,"bounded trail")
	painter.resume_anchor(node)
	check(painter.style.id=="paladin/0","wrong look after overlapping casts")
	node.queue_free()
	for i in 96:
		painter.pulse("burst",Vector3.ZERO,3,.4)
		painter.pulse("hit",Vector3.ZERO,.5,.24)
	painter.time+=.1
	painter.paint(Vector3.ZERO,false,false,false,false)
	check(painter._moving.is_empty() and painter._auras.is_empty(),"stale flight or shield")
	check(painter._pulses.size()==Stage.MAX_PULSES and painter._sparks.size()==Stage.MAX_SPARKS,"overflow")
	check(painter.used<=Stage.LIMIT,"batch cap")
	painter.clear()
	check(painter.multimesh.visible_instance_count==0 and not painter.visible,"transition reset")
	painter.free()
	print("Skill signatures | plans ",total," | errors ",errors)
	quit(1 if errors else 0)
