extends RefCounted
## Metadatos de variantes de élite; sin scheduler ni efectos en este ticket.
# intervalMs=0 cuando no existe período discreto; warningMs=0 si no consta.
const ROWS := [
	["veloz","mk1","passive",0,0,"none",{"label":"Veloz","speedMultiplier":1.6}],
	["blindado","mk1","passive",0,0,"none",{"label":"Blindado","hpMultiplier":1.8}],
	["furioso","mk1","passive",0,0,"none",{"label":"Furioso","damageMultiplier":1.7}],
	["lider","mk3,z11","proximity",0,0,"support",{"label":"Líder","legacyRadius":170}],
	["tele","AFE,afeTick","periodic",0,0,"circle",{"intervalMinMs":5000,"intervalMaxMs":8000,"legacyDistanceMin":120,"legacyOffset":80}],
	["vamp","AFE,afeTick","proximity",0,0,"support",{"legacyDistance":150,"healFractionPerSecond":0.03}],
	["refl","AFE,hu27","on_hit",400,0,"single",{"legacyFraction":0.03}],
	["cong","AFE,afeTick","periodic",6000,0,"circle",{"projectiles":10,"legacyDistance":420}],
	["fund","AFE,kill","on_death",0,1200,"circle",{"legacyRadius":90}],
	["prisn","AFE,afeTick","periodic",9000,600,"circle",{"legacyDistance":300,"legacyRadius":34,"rootMs":1400}],
	["orbi","AFE,afeTick","proximity",800,0,"circle",{"orbitCount":2,"legacyRadiusOffset":28}],
	["plag","AFE,afeTick","periodic",2600,0,"circle",{"durationMs":6000,"legacyRadius":46}],
	["secret-ring","SEC,z8","periodic",5000,0,"circle",{"projectiles":12}],
	["secret-summon","SEC,z8,minN","periodic",5000,0,"support",{"requestedMinions":3,"legacyMinionCheck":6}],
	["secret-slam","SEC,z8","periodic",5000,1100,"circle",{"markers":3,"legacyRadius":55}],
	["goblinT","VAR.goblinT,lz11,step","proximity",0,0,"none",{"legacyChance":0.18,"escapeMs":14000,"legacyDistance":520}],
	["miniboss","miniBoss,AFE","on_spawn",0,0,"none",{"fieldCount":2,"otherCount":1,"affixCount":3}],
	["summoner","summonTick,minN","periodic",15000,0,"support",{"slots":3,"initialDelaysMs":[0,2000,4000]}],
	["boss-ground","step","periodic",4000,1000,"circle",{"legacyRadius":70}],
	["boss-minions","step,minN","periodic",10000,0,"support",{"requestedMinions":3,"legacyMinionCheck":6}]
]

static func _make(row: Array) -> Dictionary:
	return {"id":row[0],"source":"js/main.js:"+row[1],"trigger":row[2],"intervalMs":row[3],
		"warningMs":row[4],"shape":row[5],"legacyParams":row[6].duplicate(true),"implementation":"descriptive_only"}

static func get_affix(id: String) -> Dictionary:
	for row in ROWS:
		if id == row[0]: return _make(row)
	return {}

static func list_affixes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in ROWS: out.append(_make(row))
	return out
