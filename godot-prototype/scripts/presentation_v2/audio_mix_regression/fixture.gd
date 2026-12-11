extends RefCounted
const AMBIENCE := ["forest_open","forest_sheltered","forest_settlement","forest_depths","ash_open","ash_sheltered","ash_settlement","ash_depths","frost_open","frost_sheltered","frost_settlement","frost_depths","citadel_open","citadel_sheltered","citadel_settlement","citadel_depths","abyss_open","abyss_sheltered","abyss_settlement","abyss_depths"]
const FAMILIES := ["goblin","ogre","archer","cultist","mage","wolf","wolfdark","frostwolf","spider","scorp","skeleton","archerS","ghoul","ghost","wraith","knight","imp","lavaImp","treant","golem","bat","slime"]
const SKILLS := [{"skillId":"guerrero/0","runeIndex":-1,"cue":"impact"},{"skillId":"cazador/0","runeIndex":-1,"cue":"impact"},{"skillId":"arcanista/0","runeIndex":-1,"cue":"impact"},{"skillId":"paladin/0","runeIndex":-1,"cue":"projectile"},{"skillId":"asesino/0","runeIndex":-1,"cue":"dodge"},{"skillId":"nigromante/0","runeIndex":-1,"cue":"projectile"},{"skillId":"monje/0","runeIndex":-1,"cue":"projectile"}]
const MODES := ["exploration","combat","boss"]
static func creature_event(family:String,semantic:String,now:int)->Dictionary:
	var kind:String={"presence":"creature_presence","attack":"melee","defeat":"death"}.get(semantic,"")
	return {"confirmed":true,"id":"fixture/"+family+"/"+semantic,"kind":kind,"creatureFamily":family,"creatureSemantic":semantic,"nowMs":now,"position":Vector3.ZERO}
static func skill_event(row:Dictionary,now:int,play_audio:bool,phase:String="effect")->Dictionary:
	return {"confirmed":true,"id":"fixture/"+row.skillId+"/"+str(now),"skillId":row.skillId,"runeIndex":row.runeIndex,"operationIndex":0,"nowMs":now,"position":Vector3.ZERO,"direction":Vector3.FORWARD,"durationMs":250,"radius":1.0,"phase":phase,"playAudio":play_audio}
