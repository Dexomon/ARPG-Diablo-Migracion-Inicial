extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
const Affixes=preload("res://scripts/integration/elite_affixes.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var seen:Dictionary={}
	var vampires:=0
	var stable:=true
	for i in range(1000):
		var id:="f0/roam/%d/0"%i
		var a:=Affixes.select(id,{"archetype":"élite"})
		stable=stable and a==Affixes.select(id,{"archetype":"élite"})
		seen[a.base]=true
		if a.vampiric:vampires+=1
	print("AFFIX_DISTRIBUTION: keys=",seen.keys()," vampires=",vampires," stable=",stable)
	check(stable and seen.size()==3 and vampires>150 and vampires<350,"deterministic selection and variety")
	check(Affixes.select("normal",{"archetype":"normal"}).is_empty() and Affixes.select("summon/f0/001",{"archetype":"élite"}).is_empty(),"ordinary and summons excluded")
	for key in Affixes.BASE_IDS:
		var actor:=Enemy.new()
		actor.encounter_profile={"archetype":"élite","health":100,"damage":20}
		actor.elite_affixes={"base":key,"vampiric":true}
		root.add_child(actor)
		actor.set_physics_process(false)
		var f:=Affixes.factors(actor.elite_affixes)
		check(actor.health.maximum==roundi(100.0*float(f.health)) and actor.damage_amount==roundi(20.0*float(f.damage)) and is_equal_approx(actor.move_speed,2.4*float(f.speed)),"exact base factor "+key)
		check(actor.encounter_profile.health==100 and actor.encounter_profile.damage==20,"canonical profile unchanged "+key)
		check(actor._affix_label.visible and actor.inspection().affixes==Affixes.label(actor.elite_affixes),"readable affix "+key)
		actor.receive_hit(20)
		var before:int=actor.health.current
		actor._tick_vampiric(.5,4.0)
		check(actor.health.current==before,"no premature regen "+key)
		paused=true
		actor._tick_vampiric(1.0,4.0)
		paused=false
		check(actor.health.current==before,"pause freezes regen "+key)
		actor._tick_vampiric(.5,4.0)
		check(actor.health.current==before+roundi(float(actor.health.maximum)*.03),"three percent regen "+key)
		before=actor.health.current
		actor._tick_vampiric(1.0,9.0)
		check(actor.health.current==before,"outside contact radius "+key)
		actor.receive_hit(actor.health.maximum)
		actor._tick_vampiric(1.0,0.0)
		check(actor.health.current==0 and not actor._affix_label.visible,"no resurrection "+key)
		actor.free()
	var plain:=Enemy.new()
	root.add_child(plain)
	plain.set_physics_process(false)
	check(plain._affix_label==null and plain.health.maximum==56 and plain.damage_amount==12,"plain actor unchanged")
	plain.free()
	print("ELITE_AFFIXES: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
