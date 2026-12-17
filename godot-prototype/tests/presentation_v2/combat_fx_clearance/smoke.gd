extends SceneTree
const Budget=preload("res://scripts/presentation_v2/combat_fx_clearance/fx_budget.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Specs=preload("res://scripts/skill_execution_core/execution_spec.gd")
const Stage=preload("res://scripts/expeditions_c/skills/stage.gd")
const EnemyFX=preload("res://scripts/expeditions_c/enemy_fx.gd")
const Motion=preload("res://scripts/expeditions_c/enemy_motion.gd")
const Creatures=preload("res://scripts/encounter_core/creature_catalog.gd")
const Attacks=preload("res://scripts/integration/encounter_attack.gd")
class Actor:
	extends Node3D
	var timer:=0.4
	var attack_plan:={}
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var world:=Node3D.new()
	root.add_child(world)
	var stage:=Stage.new()
	world.add_child(stage)
	var fx:=EnemyFX.new()
	world.add_child(fx)
	var ctx:={"origin":Vector3.ZERO,"aim":Vector3.RIGHT}
	var total:=0
	var anchor:=Node3D.new()
	world.add_child(anchor)
	stage.begin(Specs.compose("paladin/0"),ctx)
	stage.bind_anchor(anchor,"flight",.11,Vector3.RIGHT,0)
	var original_transform:=anchor.global_transform
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		for skill in Catalog.list_for_class(cls):
			var plan:=Specs.compose(skill.id)
			var exact:=plan.duplicate(true)
			stage.begin(plan,ctx)
			stage.pulse("burst",Vector3(total%8,0,total/8),2,.49)
			stage.pulse("hit",Vector3.ZERO,.5,.24)
			check(plan==exact and stage.style.id==skill.id,"actual cast plan identity")
			total+=1
			if total%14==0:
				stage.time+=.04
				stage.paint(Vector3.ZERO,false,false,false,false)
				var view:=Budget.batch(stage,Stage.LIMIT)
				check(view.available and view.inSync and view.used<=Stage.LIMIT,"batch within cap")
				check(stage._pulses.size()<=Stage.MAX_PULSES and stage._sparks.size()<=Stage.MAX_SPARKS,"bounded records")
				check(anchor.global_transform==original_transform,"no anchor mutation")
	check(total==140,"140 canonical base skills")
	var seen:={}
	var actors:Array=[]
	for creature in Creatures.list_creatures():
		var boss:bool="jefe" in creature.archetypes
		var family:=Motion.family(creature.id,boss)
		if seen.has(family):continue
		seen[family]=true
		var spec:=Attacks.spec(creature.patternId,boss)
		var actor:=Actor.new()
		world.add_child(actor)
		actor.position=Vector3(actors.size()%8,0,actors.size()/8)
		actor.attack_plan=Attacks.plan(spec,actor.position,actor.position+Vector3.RIGHT*4)
		var original:=actor.attack_plan.duplicate(true)
		fx.arm(actor,actor.attack_plan,.8,Motion.STYLES[family])
		check(actor.attack_plan==original,"real enemy plan intact")
		actors.append(actor)
	fx.set_physics_process(false)
	fx._physics_process(.016)
	check(seen.size()==27 and fx._swings.size()==27,"27 overlapping families")
	var a:=Budget.batch(stage,Stage.LIMIT)
	var b:=Budget.batch(fx,EnemyFX.LIMIT)
	check(a.inSync and b.inSync and b.used<=EnemyFX.LIMIT,"real batches sampled")
	var records:=Budget.stage_records(stage)
	check(records.get("moving")==1 and records.get("pulses")<=Stage.MAX_PULSES and Budget.stage_records(fx).get("swings")==27,"actual tracked records")
	var selection:=Budget.select(a,b,96,{"criticalOmitted":1})
	check(selection.extraDecoration<=24 and selection.keepTelegraphs and selection.keepProjectiles and selection.keepHitConfirmation,"optional budget only")
	for i in actors.size():
		fx.release(actors[i],i%2==0,actors[i].position)
		fx.release(actors[i],i%2!=0,Vector3.ZERO)
		check(fx._swings[actors[i].get_instance_id()].hit==(i%2==0),"confirmed hit/miss not rewritten")
	fx._physics_process(.4)
	fx._physics_process(.1)
	check(fx._swings.is_empty() and fx.used==0 and not fx.visible,"enemy recycle")
	anchor.queue_free()
	stage.time+=2
	stage.paint(Vector3.ZERO,false,false,false,false)
	check(stage._moving.is_empty(),"queued anchor pruned")
	stage.clear()
	check(stage.used==0 and stage.multimesh.visible_instance_count==0 and not stage.visible,"stage teardown")
	var low:={"available":true,"inSync":true,"used":0,"limit":2048,"headroom":2048}
	var high:={"available":true,"inSync":true,"used":2048,"limit":2048,"headroom":0}
	check(Budget.select(low,low,1000).extraDecoration==96,"bounded normal")
	check(Budget.select(low,high,1000).extraDecoration==0 and Budget.select(low,high,1000).keepTelegraphs,"saturation protects gameplay")
	check(Budget.select({},low,100).extraDecoration==0 and Budget.select({"available":true,"inSync":true},low,100).extraDecoration==0,"unknown fallback")
	print("D173_BATCH skill=",a," enemy=",b)
	world.free()
	print("GODOT-173D: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
