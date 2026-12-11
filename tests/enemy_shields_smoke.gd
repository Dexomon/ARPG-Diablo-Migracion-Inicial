extends SceneTree
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
var receipts:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var count:=0
	for i in 1000:
		if Enemy.regional_shield_eligible("spawn/f0/0/roam/%03d/0"%i):count+=1
	check(count>0 and count<200,"deterministic shield subset")
	check(not Enemy.regional_shield_eligible("summon/f0/001"),"summon excluded")
	var actor:=Enemy.new()
	actor.shield_enabled=true
	root.add_child(actor)
	actor.set_physics_process(false)
	actor.defeated.connect(func(_enemy):receipts+=1)
	var hp:int=actor.health.maximum
	var capacity:=roundi(float(hp)*.5)
	check(actor.shield_remaining==capacity and actor.inspection().shield==capacity,"half max HP shield")
	actor.health.invulnerable=true
	check(not actor.receive_hit(5) and actor.shield_remaining==capacity,"invulnerable hit ignored")
	actor.health.invulnerable=false
	check(not actor.receive_hit(0) and actor.shield_remaining==capacity,"zero damage ignored")
	check(actor.receive_hit(5) and actor.health.current==hp and actor.shield_remaining==capacity-5 and receipts==0,"absorption counts as hit without HP or defeat")
	check(actor.receive_hit(capacity-5+7) and actor.health.current==hp-7 and actor.shield_remaining==0,"spillover exactly once")
	check(not actor._shield_ring.visible,"broken ring hidden")
	check(actor.receive_hit(hp) and receipts==1 and not actor.health.alive(),"one defeat")
	check(not actor.receive_hit(hp) and receipts==1,"dead actor cannot replay")
	actor.free()
	var restored:=Enemy.new()
	restored.shield_enabled=true
	restored.initial_shield=0
	root.add_child(restored)
	restored.set_physics_process(false)
	check(restored.shield_remaining==0 and restored._shield_ring==null,"broken shield retained across materialization")
	restored.free()
	var plain:=Enemy.new()
	root.add_child(plain)
	plain.set_physics_process(false)
	check(plain.shield_remaining==0 and plain._shield_ring==null and plain.receive_hit(1),"regular actor unchanged")
	plain.free()
	print("ENEMY_SHIELDS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
