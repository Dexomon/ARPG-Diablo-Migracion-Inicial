extends SceneTree
const Affix = preload("res://scripts/world_v2/elite_affix_compatibility/affix_compatibility.gd")
func _initialize()->void:
	var member: Dictionary={"id":"pack-v2/f1/fixture","creatureId":"ash-mage","archetype":"élite"}
	var flags: Dictionary={"base":"fast","vampiric":true,"leader":true,"regionalShield":true,"summoner":true,"wanderingBoss":false,"campaignElite":false,"guardianPhaseShield":false,"confirmed":true}
	if not Affix.inspect(member,flags,1).get("compatible",false):
		quit(1)
		return
	member.id="pack-alt/fixture"
	if Affix.inspect(member,flags,1).get("compatible",true):
		quit(1)
		return
	member.id="summon/fixture"
	if Affix.inspect(member,flags,1).get("compatible",true):
		quit(1)
		return
	print("098B candidate smoke OK")
	quit(0)
