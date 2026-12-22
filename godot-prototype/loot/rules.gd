extends RefCounted

const Curves := preload("../balance/curves.gd")
const Stats := preload("../balance/character.gd")
const SOURCES := ["normal","élite","minijefe","jefe","contrato","alijo","fisura","fisura-extrema"]
const NAMES := ["común","poco común","épico","legendario","mítico","primordial"]
const TABLE := {0:[60,30,9,1,0,0],1:[50,32,14,3.8,.2,0],2:[42,34,18,5.5,.5,0],3:[35,35,22,7,1,0],
	8:[20,30,35,12,2.9,.1],13:[10,25,40,20,4.8,.2],23:[5,15,45,28,6.6,.4]}
const BOUNDS := {"encounterLevel":[1,70],"playerLevel":[1,70],"difficultyIndex":[0,23],"unlockedTorment":[0,20],"highestRift":[0,100]}
const WHITESPACE := [9,10,11,12,13,32,160,5760,8232,8233,8239,8287,12288,65279]

static func valid_key(value: Variant) -> bool:
	if not value is String or value.to_utf16_buffer().size()>256: return false
	for ch in value:
		var cp: int = ch.unicode_at(0)
		if cp not in WHITESPACE and not (cp>=8192 and cp<=8202): return true
	return false

static func context(input: Dictionary) -> Dictionary:
	if not valid_key(input.get("encounterId")) or not valid_key(input.get("rewardId")): return {}
	if input.get("source") not in SOURCES or not Stats.MAIN.has(input.get("cls")): return {}
	var c := {"encounterId":input.encounterId,"rewardId":input.rewardId,"source":input.source,"cls":input.cls}
	for k in BOUNDS:
		var value: Variant = input.get(k,0 if k in ["highestRift","unlockedTorment"] else null)
		if not Curves.integer(value,BOUNDS[k][0],BOUNDS[k][1]): return {}
		c[k] = int(value)
	if c.difficultyIndex>=4 and (c.encounterLevel!=70 or c.playerLevel!=70 or c.unlockedTorment<c.difficultyIndex-3): return {}
	return {"encounterId":c.encounterId,"rewardId":c.rewardId,"source":c.source,"encounterLevel":c.encounterLevel,
		"difficultyIndex":c.difficultyIndex,"cls":c.cls,"playerLevel":c.playerLevel,"unlockedTorment":c.unlockedTorment,"highestRift":c.highestRift}

static func probabilities(c: Dictionary) -> Dictionary:
	var d: int = c.difficultyIndex
	var lo := 0
	var hi := 23
	for key in TABLE:
		if key<=d: lo=key
		if key>=d:
			hi=key
			break
	var f := float(d-lo)/(hi-lo) if hi!=lo else 0.
	var level := mini(c.playerLevel,c.encounterLevel)
	var weights := {}
	var total := 0.
	for i in NAMES.size():
		var w: float = TABLE[lo][i]+(TABLE[hi][i]-TABLE[lo][i])*f
		if (i==3 and level<20) or (i==4 and level<45) or (i==5 and (level!=70 or d<8 or c.highestRift<25)): w=0.
		weights[NAMES[i]]=w
		total+=w
	for name in weights: weights[name]/=total
	return weights
