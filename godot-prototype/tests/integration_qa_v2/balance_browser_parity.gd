extends SceneTree
const Curves=preload("res://balance/curves.gd")
const Encounter=preload("res://balance/encounter.gd")
const Combat=preload("res://balance/combat.gd")
const Loot=preload("res://loot/api.gd")
const Odds=preload("res://scripts/items/loot_odds.gd")
var counts:Dictionary={}
var failures:=0
var _difference:=""
func _same(a:Variant,b:Variant,path:String="$")->bool:
	if not _difference.is_empty():return false
	if typeof(a) in [TYPE_INT,TYPE_FLOAT]:
		return typeof(b) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(a)) and is_finite(float(b)) and absf(float(a)-float(b))<=maxf(1e-9,absf(float(b))*1e-10)
	if typeof(a)!=typeof(b):return false
	if a is Dictionary:
		if a.size()!=b.size():
			_difference=path+" keys: "+str(a.keys())+" vs "+str(b.keys())
			return false
		for key in a:
			if not b.has(key):
				_difference=path+" missing "+str(key)
				return false
			if not _same(a[key],b[key],path+"."+str(key)):
				if _difference.is_empty():_difference=path+"."+str(key)+" "+str(a[key])+" vs "+str(b[key])
				return false
		return true
	if a is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if not _same(a[i],b[i],path+"["+str(i)+"]"):return false
		return true
	return a==b

func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	var file:=FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if file==null:
		push_error("Expected browser balance audit JSONL")
		quit(2)
		return
	while file.get_position()<file.get_length():
		var line:=file.get_line()
		if line.is_empty():continue
		var row=JSON.parse_string(line)
		if not row is Dictionary:
			failures+=1
			continue
		var kind:String=row.kind
		counts[kind]=int(counts.get(kind,0))+1
		_difference=""
		if not _compare(row):
			failures+=1
			if failures<=15:push_error("BALANCE PARITY "+kind+" row "+str(counts[kind])+" context "+str(row.get("context",row.get("level","")))+" difference "+_difference)
	var expected:Dictionary={"catalog":1,"power":70,"levelXp":69,"enemy":11760,"defense":210,"attack":210,"difficulty":24,"budget":130,"paragonXp":7,"bonus":28,"loot":924}
	print("BALANCE_BROWSER_PARITY counts=",counts," failures=",failures)
	quit(0 if failures==0 and counts==expected else 1)

func _compare(r:Dictionary)->bool:
	match r.kind:
		"catalog":return _same(Loot.base_catalog(),r.expected)
		"power":return _same(Curves.reference_power(r.level),r.expected)
		"levelXp":return _same(Curves.level_xp(r.level),r.expected)
		"difficulty":return _same(Curves.difficulty(r.index),r.expected)
		"budget":return _same(Curves.budget(r.level),r.expected)
		"paragonXp":return _same(Curves.paragon_xp(r.rank),r.expected)
		"bonus":return _same(Curves.bonus(r.category,r.rank),r.expected)
		"attack":return _same(Combat.attack(r.input),r.expected)
		"defense":return _same(Combat.defense(r.input),r.expected)
		"enemy":
			var actual:=Encounter.enemy(r.level,r.index,r.archetype)
			if not _same(actual,r.expected):return false
			for i in r.players.size():
				if not _same(Encounter.reward(actual,r.players[i]),r.xp[i]):return false
			return true
		"loot":
			var c:Dictionary=r.context
			for k in ["encounterLevel","playerLevel","difficultyIndex","unlockedTorment","highestRift"]:c[k]=int(c[k])
			if not _same(Loot.rarity_probabilities(c),r.probabilities) or not _same(Odds.probabilities(c),r.probabilities) or not _same(Odds.ancestral(c),r.ancestral):return false
			var item:=Loot.generate(c,int(r.seed))
			if not Loot.verify_generated(item) or not _same(item,r.expected):return false
			return item.spent<=item.budget+1e-8 and item.naturalSockets<=item.maxSockets
	return false
