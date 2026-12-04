extends SceneTree

const C := preload("../../balance/curves.gd")
const Stats := preload("../../balance/character.gd")
const Power := preload("../../balance/power.gd")
const E := preload("../../balance/encounter.gd")
const Combat := preload("../../balance/combat.gd")
const Rotation := preload("../../balance/rotation.gd")

func _initialize() -> void:
	print("nivel,dificultad,arquetipo,ilvl_arma,dps_mixto,ttk_s,xp,vida,ehp_fisica")
	for level in [1,35,70]:
		for index in [0,3,8,23]:
			var ilvl: int = C.difficulty(index).maxItemLevel if level==70 else level
			var weapon := Power.base_stats("arma",ilvl,1)
			var stats := Stats.evaluate("guerrero",level,[{"id":"arma/prueba","source":"prueba","category":"arma","stat":"weapon","value":weapon.weapon}])
			var s: Dictionary = stats.effective
			var rotation := Rotation.simulate(s,"mixed",120,0.9)
			for kind in ["normal","élite","jefe"]:
				var mob := E.enemy(level,index,kind)
				var survival := Combat.defense({"level":level,"health":s.health,"physical":mob.damage,"armor":s.armor,"dodge":s.dodge})
				print("%d,%d,%s,%d,%.5f,%.5f,%.5f,%.5f,%.5f" % [level,index,kind,ilvl,rotation.dps,E.ttk(mob.health,rotation.dps),E.reward(mob,level),s.health,survival.effectiveHealth])
	quit()
