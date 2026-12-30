extends "res://scripts/enemy.gd"
## Las áreas alcanzan una vez a cada héroe que no esquivó. El enemigo base
## resuelve al objetivo original, con su animación, efectos y recuperación.
var team: Array = []
var _combo := 0

func _resolve_attack() -> bool:
	var extra_hit := false
	if not attack_plan.is_empty() and attack_plan.shape!="disk":
		for ally in team:
			if ally==target or not ally.health.alive(): continue
			if Attacks.contains(attack_plan,ally.global_position) and Combat.clear_path(self,ally):
				extra_hit=ally.receive_hit(effective_damage()) or extra_hit
	var hit := super._resolve_attack()
	if boss:
		_combo=(_combo+1)%3
		attack_spec=Attacks.spec("guardian-ring" if _combo==0 else "",true)
		reach=attack_spec.range
	return hit or extra_hit

