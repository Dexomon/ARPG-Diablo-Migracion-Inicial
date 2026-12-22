extends SceneTree

const API := preload("../../loot/economy_api.gd")
const Gems := preload("../../loot/gems_api.gd")
const Stats := preload("../../balance/character.gd")
const Power := preload("../../balance/power.gd")
const Loot := preload("../../loot/api.gd")

func composed(item: Dictionary,history: Array) -> Dictionary:
	var patch := API.contribution_patch(item,history)
	var o: Dictionary = item.original
	var aps := float(o.baseAPS) if o.slot=="arma" else 1.0
	var mods: Array = o.affixes.filter(func(a):return a.id not in patch.replaceAffixIds)
	mods.append_array(patch.affixes)
	mods.append_array(patch.starContributions)
	mods.append_array(Gems.contributions([item],"guerrero",70).contributions)
	var base := Power.base_stats(o.slot,o.ilvl,aps)
	for stat in base:
		mods.append({"category":"base-pieza","source":o.id,"id":"test/base/"+stat,"stat":stat,"value":base[stat]})
	return Stats.evaluate("guerrero",70,mods,{},aps)

func matches(a: Variant,b: Variant) -> bool:
	if b is int or b is float:
		if not (a is int or a is float): return false
		return a==b if b==floor(b) else absf(a-b)<=1e-12*absf(b)
	if typeof(a)!=typeof(b): return false
	if b is Dictionary:
		if a.size()!=b.size(): return false
		for key in b:
			if not a.has(key) or not matches(a[key],b[key]): return false
		return true
	if b is Array:
		if a.size()!=b.size(): return false
		for i in b.size():
			if not matches(a[i],b[i]): return false
		return true
	return a==b

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not f:
		quit(2)
		return
	var counts := {}
	var cycles := 0
	var rejected := 0
	var failed := 0
	while f.get_position()<f.get_length():
		var row: Dictionary = JSON.parse_string(f.get_line())
		var before: Array = row.args.duplicate(true)
		var target: Variant = self if row.op=="composed" else API
		var result: Variant = Callable(target,row.op).callv(row.args)
		var ok: bool
		if row.get("invalid",false):
			ok=result is Dictionary and result.is_empty()
			rejected+=1
		else:
			ok=matches(result,row.expected)
			if ok and row.op=="economy_transact":
				var restored: Dictionary = JSON.parse_string(JSON.stringify(result,"",false,true))
				ok=matches(API.verify_economy(restored.economy,restored.shop),result.economy)
				if row.args[1].type=="fabricate":
					var item: Dictionary = result.shop.items.back()
					var recycled := API.economy_transact(restored,{"id":"cycle","type":"salvage","itemId":item.original.id})
					var initial: Dictionary = row.args[0]
					ok=ok and not recycled.is_empty() and recycled.shop.wallet.gold<initial.shop.wallet.gold
					for key in API.MATERIALS:
						ok=ok and recycled.economy.stock[key]<=initial.economy.stock[key]
					cycles+=1
		counts[row.op]=counts.get(row.op,0)+1
		if not ok or not Loot.equal_fields(before,row.args):
			failed+=1
			if failed<=5: printerr(row.op," caso ",counts[row.op])
	if cycles!=168 or counts.get("economy_transact")!=377 or rejected!=32 or counts.get("composed")!=3: failed+=1
	print(counts," rechazos ",rejected," fallos ",failed)
	quit(1 if failed else 0)
