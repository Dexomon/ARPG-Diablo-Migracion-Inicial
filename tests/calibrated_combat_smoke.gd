extends SceneTree
const Battle = preload("res://scripts/integration/combat_bridge.gd")
const Health = preload("res://scripts/health.gd")
const Abilities = preload("res://scripts/abilities/controller.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var checks := 0
var failures := 0
func verify(ok: bool, name: String) -> void:
	checks += 1
	if ok: print("PASS: " + name)
	else:
		failures += 1
		push_error("FAIL: " + name)
func finish() -> void:
	print("CALIBRATED_COMBAT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var health = Health.new()
	health.setup(100)
	health.damage(20)
	health.resize(150)
	verify(health.current == 80 and health.maximum == 150,"gear max HP does not heal")
	health.resize(60)
	health.resize(150)
	verify(health.current == 60,"gear swap cannot regenerate")
	health.damage(60)
	health.resize(250)
	verify(not health.alive(),"resize cannot resurrect")
	health.free()
	var abilities = Abilities.new()
	abilities.configure_stats({"resourceGeneration":.5,"resourceCost":.25,"cooldown":.4})
	verify(abilities.cast("warrior_cleave",func(_s,_id): return true) and absf(abilities.resource-85.0)<1e-10 and absf(abilities.remaining("warrior_cleave")-1.8)<1e-10, "resource and cooldown modifiers affect mechanics")
	abilities.tick(.5)
	verify(absf(abilities.resource-94.0)<1e-10,"resource generation applied")
	var adapter = Battle.new()
	var available: bool = adapter.enable()
	if "--require-calibrated" in OS.get_cmdline_user_args():
		verify(available,"core available")
	if not available:
		verify(not adapter.ready() and adapter.attack_profile({}).is_empty(),"missing core fails closed")
		finish()
		return
	var stats := {"weapon":100.0,"flat":5.0,"additive":.2,"critChance":.2,"critExtra":.5,"skillDamage":.1,"attacksPerSecond":2.0,
		"armor":100.0,"resistance":100.0,"reduction":.1,"block":.2,"dodge":.1,"health":500.0}
	var core = load("res://balance/combat.gd")
	var expected: Dictionary = core.attack({"weapon":100.0,"flat":5.0,"coefficient":1.0,"mainStat":0.0,"additive":.2,
		"special":1.0,"critChance":.2,"critExtra":.5,"attacksPerSecond":2.0,"hitsPerAttack":1})
	verify(adapter.attack_profile(stats) == expected,"no double-count of main attribute")
	verify(adapter.outgoing(stats,"",.9).damage == roundi(expected.raw) and adapter.outgoing(stats,"",.1).damage == roundi(expected.critical),"critical vs normal through canonical API")
	verify(adapter.attack_profile(stats,"warrior_cleave").raw > expected.raw and adapter.attack_profile(stats,"fake").is_empty(),"skill multiplier explicit")
	var defense: Dictionary = core.defense({"level":1,"physical":100.0,"elemental":60.0,"armor":100.0,"resistance":100.0,"reduction":.1,"block":.2,"dodge":.1,"health":500.0})
	verify(adapter.incoming(stats,1,100,60,.05,.1).dodged and adapter.incoming(stats,1,100,60,.05,.1).damage == 0,"dodge")
	verify(adapter.incoming(stats,1,100,60,.7,.1).damage == roundi(defense.blockedLoss),"block")
	verify(adapter.incoming(stats,1,100,60,.7,.8).damage == roundi(defense.normalLoss),"physical+elemental mitigation")
	verify(adapter.outgoing(stats,"",-1).is_empty() and adapter.incoming(stats,1,100,0,1,0).is_empty(),"reject invalid RNG boundary")
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var player = scene.player
	player.set_physics_process(false)
	var enemies := get_nodes_in_group("enemies")
	for enemy in enemies: enemy.set_physics_process(false)
	verify(scene.calibrated and player.calibrated and scene.inventory.equipment().has("arma"),"live mode and starter weapon")
	verify(player.health.current == player.health.maximum and player.health.maximum == roundi(player.stat_preview.effective.health),"canonical live max health")
	verify(absf(player._attack_duration()-1.0/player.stat_preview.effective.attacksPerSecond)<1e-10,"APS changes timing")
	var enemy = enemies[0]
	var profile: Dictionary = adapter.encounter(1,0,"normal")
	verify(enemy.encounter_profile == profile and enemy.health.maximum == roundi(profile.health) and enemy.damage_amount == roundi(profile.damage),"canonical enemy metrics")
	var baseline: Dictionary = adapter.attack_profile(player.stat_preview.effective,"warrior_cleave")
	var old_skill_damage: float = player.stat_preview.effective.skillDamage
	var weapon: Dictionary = scene.inventory.equipment().arma
	verify(not scene.workshop.execute("star",{"itemId":weapon.id}).is_empty(),"upgrade equipped weapon")
	var upgraded: Dictionary = adapter.attack_profile(player.stat_preview.effective,"warrior_cleave")
	verify(upgraded.raw > baseline.raw and absf(player.stat_preview.effective.skillDamage-old_skill_damage-.005)<1e-10, "star updates attack skill profile")
	player.rng.seed = 987
	var deterministic := RandomNumberGenerator.new()
	deterministic.seed = 987
	var expected_hit: Dictionary = adapter.outgoing(player.stat_preview.effective,"",float(deterministic.randi())/4294967296.0)
	var old_hp: int = enemy.health.current
	verify(player._hit_calibrated(enemy) and enemy.health.current == maxi(0,old_hp-expected_hit.damage),"real enemy receives canonical resolved damage")
	var old_gold: int = scene.workshop.snapshot().shop.wallet.gold
	var old_xp: float = player.progression.snapshot().totalXp
	var expected_xp: float = adapter.xp(profile,scene.inventory.level)
	var reward_id: String = enemy.get_meta("reward_id")
	var context: Dictionary = scene._context(reward_id,"normal",1)
	var econ = load("res://loot/economy_api.gd")
	var gain: Dictionary = econ.income_quote(context)
	if enemy.health.alive(): enemy.receive_hit(enemy.health.maximum)
	verify(player.progression.snapshot().totalXp == old_xp+expected_xp and scene.workshop.snapshot().shop.wallet.gold == old_gold+gain.gold,"kill grants canonical XP and wallet income")
	var after: Dictionary = scene.workshop.snapshot()
	scene._on_enemy_defeated(enemy)
	verify(scene.workshop.snapshot() == after and scene.session.kills == 1 and scene.session.gold == 0,"duplicate death and no second gold ledger")
	var pick: Node3D
	for obj in get_nodes_in_group("interactables"):
		if obj is Pickup: pick = obj
	verify(pick != null and pick.payload.origin.difficultyIndex == 0 and pick.payload.origin.encounterLevel == 1,"loot uses frozen encounter context")
	for i in range(1,enemies.size()): enemies[i].receive_hit(enemies[i].health.maximum)
	var boss_profile := {}
	for mob in get_nodes_in_group("enemies"):
		if mob.boss:
			boss_profile = mob.encounter_profile
			mob.set_physics_process(false)
	verify(scene.boss_spawned and boss_profile == adapter.encounter(2,0,"minijefe"),"arena boss is canonical miniboss")
	# Real keyboard swing; hit must occur once at the captured APS timing.
	var boss = null
	for mob in get_nodes_in_group("enemies"):
		if mob.boss: boss = mob
	player.global_position = Vector3(0,0.1,6)
	player.heading = Vector3(0,0,-1)
	boss.global_position = Vector3(0,0.1,4.4)
	player.set_physics_process(true)
	await physics_frame
	await physics_frame
	player.rng.seed = 12345
	deterministic.seed = 12345
	var swing: Dictionary = adapter.outgoing(player.stat_preview.effective,"",float(deterministic.randi())/4294967296.0)
	var boss_hp: int = boss.health.current
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	var frames: int = ceili(player._attack_duration()*60.0)+5
	for i in range(frames): await physics_frame
	verify(boss.health.current == boss_hp-swing.damage,"keyboard swing resolves one calibrated hit")
	player.set_physics_process(false)
	var current_hp: int = player.health.current
	player.rng.seed = 456
	deterministic.seed = 456
	var expected_in: Dictionary = adapter.incoming(player.stat_preview.effective,scene.inventory.level,10,0,float(deterministic.randi())/4294967296.0,float(deterministic.randi())/4294967296.0)
	player.receive_hit(10)
	verify(player.health.current == maxi(0,current_hp-expected_in.damage),"actual incoming damage canonical")
	player.health.invulnerable = true
	current_hp = player.health.current
	verify(not player.receive_hit(100) and player.health.current == current_hp,"active dodge immunity retained")
	player.health.invulnerable = false
	await process_frame
	verify(scene.hud.stats_label.text.contains("Balance equipado (combate activo)") and scene.hud.progression_label.text.contains("Nv. %d"%scene.inventory.level),"truthful calibrated HUD")
	finish()
