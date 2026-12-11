extends SceneTree
const Workshop=preload("res://scripts/workshop/workshop_authority.gd")
const Inventory=preload("res://scripts/items/inventory.gd")
const Equipment=preload("res://scripts/integration/equipment_stats.gd")
const Loot=preload("res://scripts/integration/loot_bridge.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Progress=preload("res://scripts/progression/progression.gd")
const Paragon=preload("res://scripts/progression/paragon_allocation.gd")
var contact:=true
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var loot:=Loot.new()
	var stats:=Equipment.new()
	var inv:=Inventory.new()
	var w:=Workshop.new()
	if not loot.enable() or not stats.enable(loot) or not inv.configure_loot2(loot) or not w.enable(inv,stats,"stash-test"):
		push_error("Canonical dependencies required");quit(1);return
	check(w.bind_stash_access("class-0",func():return contact),"bind character and contact")
	var context:Dictionary={"encounterId":"stash-test","rewardId":"stash-piece","source":"alijo","encounterLevel":1,"difficultyIndex":0,"cls":"guerrero","playerLevel":1,"unlockedTorment":0,"highestRift":0}
	var item:Dictionary={}
	for seed in range(512):
		var candidate:=loot.generate(context,seed,0)
		if not candidate.is_empty() and loot.can_equip(candidate,"guerrero",1) and candidate.maxSockets>0:
			item=candidate;break
	if item.is_empty() or not inv.add(item):
		push_error("fixture item missing");quit(1);return
	if item.naturalSockets==0:
		check(not w.execute("add",{"itemId":item.id,"method":"materials"}).is_empty(),"add socket")
	check(not w.execute("insert",{"itemId":item.id,"index":0,"gemId":"training-ruby-0"}).is_empty(),"insert gem")
	check(not w.execute("star",{"itemId":item.id}).is_empty(),"star")
	check(w.set_favorite(item.id,true),"favorite")
	var owned:Dictionary=w.snapshot()
	var rev:int=w.stash_snapshot().revision
	var quote:=w.stash_quote(item.id,"bag",rev)
	contact=false
	check(not w.stash_execute(quote) and w.snapshot()==owned and inv.bag().size()==1,"outside refuge rejected")
	contact=true
	check(w.stash_execute(quote) and inv.bag().is_empty() and inv.stash().size()==1,"store exact instance")
	check(not w.stash_execute(quote) and not inv.add(item) and not inv.equip(item.id),"replay duplicate equip blocked")
	check(w.snapshot()==owned and w.is_favorite(item.id),"wrapper and ledger unchanged")
	check(w.quote("remove",{"itemId":item.id,"index":0}).is_empty() and w.execute("remove",{"itemId":item.id,"index":0}).is_empty() and w.snapshot()==owned,"stored operation blocked")
	check(not w.merchant_snapshot("class-0",100).get("offers",[]).any(func(row):return row.itemId==item.id),"not sellable")
	var progression:=Progress.new(stats.required)
	var paragon:=Paragon.new(progression)
	var wire:=Profile.capture(progression,inv,w,0,paragon)
	var saved:Dictionary=JSON.parse_string(JSON.stringify(wire,"",false,true))
	var restored:=Profile.reconstruct(saved,loot,stats,"stash-restore")
	check(not restored.is_empty(),"checkpoint reconstruct")
	if restored.is_empty():quit(1);return
	check(restored.inventory.stash()==[item] and restored.workshop.snapshot()==owned and restored.workshop.is_favorite(item.id),"same instance wrappers and favorite after JSON")
	var duplicate:=saved.duplicate(true)
	duplicate.inventory.bag.append(duplicate.inventory.stash[0])
	check(Profile.reconstruct(duplicate,loot,stats,"stash-bad").is_empty(),"duplicate location rejected")
	var missing:=saved.duplicate(true)
	missing.inventory.erase("stash")
	check(Profile.reconstruct(missing,loot,stats,"stash-missing").is_empty(),"orphan wrapper rejected")
	rev=w.stash_snapshot().revision
	quote=w.stash_quote(item.id,"stash",rev)
	var forged:=quote.duplicate(true)
	forged.characterId="other"
	check(not w.stash_execute(forged),"foreign character rejected")
	check(w.stash_execute(quote) and inv.stash().is_empty() and inv.bag()==[item] and w.snapshot()==owned,"withdraw exact unchanged instance")
	check(inv.equip(item.id) and not w.stash_quote(item.id,"bag",w.stash_snapshot().revision).allowed,"equipped excluded")
	print("STASH_AUTHORITY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
