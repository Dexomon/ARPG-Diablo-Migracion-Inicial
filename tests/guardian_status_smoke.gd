extends SceneTree
const HUD=preload("res://scripts/hud.gd")
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var h:=HUD.new()
	root.add_child(h)
	var b:=Enemy.new()
	b.boss=true
	b.phases_enabled=true
	root.add_child(b)
	b.set_physics_process(false)
	b.health.setup(100)
	b.creature_content["creatureId"]="forest-rey-esqueleto"
	h.show_target(b.inspection())
	var v=h._guardian_status
	check(v.visible and v.inspection().loaded and v.inspection().caption=="Fase 1/4","confirmed initial phase")
	b.receive_hit(31)
	h.show_target(b.inspection())
	check(v.inspection().caption=="Fase 2/4","actual phase transition")
	b.receive_hit(55)
	h.show_target(b.inspection())
	check(v.inspection().caption=="Fase 4/4 · Escudo","actual shield")
	var n:int=v.inspection().cached
	for i in range(20):h.show_target(b.inspection())
	check(v.inspection().cached==n,"cache stable")
	var snap:=b.inspection()
	snap["windup"]=true
	snap["phasePulse"]=true
	h.show_target(snap)
	check(v.inspection().caption.contains("¡Pulso!"),"confirmed warning DTO")
	for id in v.IDS:
		snap["guardianId"]=id
		h.show_target(snap)
		check(v.inspection().loaded,"emblem "+id)
	snap["guardianId"]="unknown"
	h.show_target(snap)
	check(not v.visible and not v.inspection().loaded,"unknown clears")
	h.show_target(b.inspection())
	h.show_target({})
	check(not v.visible and v.inspection().caption.is_empty(),"no target clears")
	b.receive_hit(100)
	h.show_target(b.inspection())
	check(not v.visible,"dead guardian clears")
	h.free()
	b.free()
	print("GUARDIAN_STATUS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
