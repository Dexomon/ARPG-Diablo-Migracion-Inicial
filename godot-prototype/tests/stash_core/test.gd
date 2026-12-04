extends SceneTree
const S=preload("res://scripts/stash_core/stash_rules.gd")
const F=preload("res://scripts/stash_core/filter_rules.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(msg)
func _initialize()->void:
	var s:=S.empty("hero")
	var a={"characterId":"hero","inventoryCapacity":24,"inventoryRevision":2,"bagIds":["a","b"],"equippedIds":["helm"],"stashIds":[],"inRefuge":true}
	var req={"itemId":"a","from":"bag","to":"stash","revision":0}
	var q:=S.quote_move(s,req,a)
	var next:=S.commit(s,q,a)
	ck(q.allowed and next.ids==["a"] and s.ids.is_empty(),"atomic deposit candidate")
	ck(S.commit(next,q,a).is_empty(),"stale replay")
	var corrupted:=q.duplicate()
	corrupted.itemId="helm"
	ck(S.commit(s,corrupted,a).is_empty(),"equipped forbidden")
	a.bagIds=["b"]
	a.stashIds=["a"]
	a.inventoryRevision=3
	ck(S.validate(next,a),"ownership transition")
	q=S.quote_move(next,{"itemId":"a","from":"stash","to":"bag","revision":1},a)
	ck(S.commit(next,q,a).ids.is_empty(),"withdraw")
	a.inventoryRevision=4
	ck(S.commit(next,q,a).is_empty(),"stale inventory")
	a.inRefuge=false
	ck(not S.quote_move(next,{"itemId":"a","from":"stash","to":"bag","revision":1},a).allowed,"outside refuge")
	a.inRefuge=true
	a.bagIds.append("a")
	ck(not S.validate(next,a),"duplicate ownership")
	a.bagIds=[]
	for i in 24: a.bagIds.append("item"+str(i))
	ck(S.quote_move(next,{"itemId":"a","from":"stash","to":"bag","revision":1},a).reason=="bag_full","bag full")
	var f:=F.default_filter()
	ck(F.validate(f),"valid default")
	var loot=load("res://loot/api.gd") if ResourceLoader.exists("res://loot/api.gd") else null
	if loot!=null:
		for n in 250:
			var item:Dictionary=loot.generate({"cls":"guerrero","encounterLevel":30,"playerLevel":30,"difficultyIndex":2,"source":"normal","encounterId":"filter-test","rewardId":"test-reward"},n,0)
			if item.is_empty(): ck(false,"loot context"); break
			ck(F.matches(item,f),"default matches actual loot")
			var filter:=f.duplicate(true)
			filter.slots=[item.slot]
			filter.minRarity=item.rarity
			filter.qualities=[item.quality]
			filter.minIlvl=item.ilvl
			if not item.affixes.is_empty(): filter.affixes=[item.affixes[0].stat]
			ck(F.matches(item,filter),"exact filters")
			filter.minIlvl=int(item.ilvl)+1
			ck(not F.matches(item,filter),"higher ilvl rejects")
	f.slots=["arma","arma"]
	ck(not F.validate(f),"duplicates")
	print("STASH_FILTER ",checks-failures,"/",checks)
	quit(1 if failures else 0)
