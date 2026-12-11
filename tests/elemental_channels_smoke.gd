extends SceneTree
const Elements=preload("res://scripts/integration/elemental_channels.gd")
const Bridge=preload("res://scripts/integration/combat_bridge.gd")
const Enemy=preload("res://scripts/enemy.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	check(Elements.channel("forest-wolf").fraction==0.0,"physical wolf")
	check(Elements.channel("ice-frostwolf").id=="ice","frost creature")
	check(Elements.channel("abyss-lavaImp").id=="fire","fire creature")
	check(Elements.channel("desert-matriarca-arana").id=="poison","multiword guardian key")
	check(Elements.channel("").fraction==0.0,"unknown defaults to physical")
	check(Elements.split(100,.35)=={"physical":65.0,"elemental":35.0},"conserved mixed damage")
	check(Elements.split(100,-.1).is_empty() and Elements.split(100,1.1).is_empty() and Elements.split(100,NAN).is_empty(),"invalid fractions rejected")
	var bridge:=Bridge.new()
	check(bridge.enable(),"canonical defense available")
	var stats:Dictionary={"armor":0.0,"resistance":0.0,"reduction":0.0,"block":0.0,"dodge":0.0,"health":1000.0}
	var p:Dictionary=bridge.incoming(stats,20,100.0,0.0,.9,.9)
	var m:Dictionary=bridge.incoming(stats,20,50.0,50.0,.9,.9)
	check(not p.is_empty() and p==m,"without mitigation raw total preserved")
	stats.resistance=500.0
	var resistant:Dictionary=bridge.incoming(stats,20,50.0,50.0,.9,.9)
	var physical:Dictionary=bridge.incoming(stats,20,100.0,0.0,.9,.9)
	check(resistant.damage<m.damage and physical.damage==p.damage,"resistance mitigates elemental only")
	stats.resistance=0.0
	stats.armor=500.0
	var armored:Dictionary=bridge.incoming(stats,20,50.0,50.0,.9,.9)
	var pure:Dictionary=bridge.incoming(stats,20,0.0,100.0,.9,.9)
	check(armored.damage<m.damage and pure.damage==m.damage,"armor mitigates physical only")
	var mob:=Enemy.new()
	mob.set_meta("region_spawn_id","test/roam/1/0")
	mob.creature_content={"creatureId":"abyss-lavaImp","patternId":"ground-ring","tint":"#D08A55","modelKey":"placeholder"}
	root.add_child(mob)
	mob.set_physics_process(false)
	check(mob.inspection().damageType=="Fuego" and is_equal_approx(float(mob.inspection().elementalFraction),.9),"regional actor projects elemental channel")
	mob.free()
	print("ELEMENTAL_CHANNELS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
