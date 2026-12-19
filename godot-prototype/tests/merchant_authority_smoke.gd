extends SceneTree
const Workshop=preload("res://scripts/workshop/workshop_authority.gd")
const Inventory=preload("res://scripts/items/inventory.gd")
const Equipment=preload("res://scripts/integration/equipment_stats.gd")
const Bridge=preload("res://scripts/integration/loot_bridge.gd")
const Trade=preload("res://scripts/merchant_core/trade.gd")
var failures:=0
var checks:=0
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures+=1; push_error(label)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var bridge:=Bridge.new()
	var equipment:=Equipment.new()
	var inv:=Inventory.new()
	var w:=Workshop.new()
	if not bridge.enable() or not equipment.enable(bridge) or not inv.configure_loot2(bridge) or not w.enable(inv,equipment,"merchant-test"):
		push_error("canonical dependencies missing"); quit(1); return
	var state: Dictionary={"level":1,"paragonRank":0,"xp":0.0}
	var baseline: Dictionary=w.preview(inv.character_class,state)
	var first: Dictionary=w.preview_diagnostics()
	var altered:=state.duplicate(true)
	altered.xp=12.0
	check(not baseline.is_empty() and w.preview(inv.character_class,altered)==baseline and w.preview_diagnostics().hits==first.hits+1,"XP-only preview uses same cache")
	var returned:=w.preview(inv.character_class,state)
	returned.effective.health=-100
	check(w.preview(inv.character_class,state)==baseline,"cached result defensive copy")
	check(w.preview(inv.character_class,state,{"area":true})==w._preview_loadout(inv.character_class,state,inv.equipment(),{"area":true},{},[]),"context cache matches uncached evaluator")
	var now:=1000
	var model:=w.merchant_snapshot("character-test",now)
	check(Trade.valid(model) and not model.fixture and model.balance==30000,"real snapshot")
	var buys: Array=model.offers.filter(func(o): return o.action=="buy")
	check(not buys.is_empty() and buys.size()<=w.MERCHANT_STOCK_LIMIT,"canonical stock")
	if buys.is_empty(): quit(1); return
	var coverage:Dictionary={}
	for offer in buys:coverage[offer.slot]=int(coverage.get(offer.slot,0))+1
	check(coverage.has("arma") and coverage.has("anillo") and not coverage.has("pecho") and not coverage.has("casco") and coverage.values().all(func(n):return n<=3),"travel stock and per-slot limit")
	var plain := {"slot":"botas","affixes":[]}
	var plated := {"slot":"botas","affixes":[{"stat":"armor","value":1.0}]}
	check(w.Assortment.accepts("herrero",plated) and not w.Assortment.accepts("herrero",plain),"only plated boots at smith")
	check(w.Assortment.accepts("mercader",plain) and not w.Assortment.accepts("mercader",plated),"light boots at merchant")
	for slot in ["anillo","amuleto","cinto"]:
		check(not w.Assortment.accepts("herrero",{"slot":slot}),"smith excludes "+slot)
	check(inv.capacity==60,"larger backpack")
	var row: Dictionary=buys[0]
	var original:Dictionary=w.merchant_piece(row.id,model.revision)
	var snapshot:Dictionary=w.snapshot()
	var prospective:Dictionary=w.preview_merchant(row.id,model.revision,inv.character_class,state)
	check(not prospective.is_empty() and not original.is_empty() and w.snapshot()==snapshot and not inv.owns(row.itemId),"unowned offer preview pure")
	check(w.preview_merchant(row.id,model.revision-1,inv.character_class,state).is_empty(),"stale comparison rejected")
	var q:=Trade.quote(model,row.id,now)
	var receipt:=w.merchant_receipt()
	var req:=Trade.intent(model,q,now,receipt)
	var forged:=req.duplicate(true)
	forged.quote.price-=1
	var before:=w.snapshot()
	check(w.merchant_execute("character-test",forged,now).is_empty() and w.snapshot()==before and inv.bag().is_empty(),"forged price fails closed")
	check(w.merchant_execute("character-test",req,now).is_empty(),"nonce consumed on rejection")
	req=Trade.intent(model,q,now,w.merchant_receipt())
	var result:=w.merchant_execute("character-test",req,now)
	check(not result.is_empty() and inv.owns(row.itemId) and w.wallet_gold()==30000-row.price,"purchase exact debit and canonical item")
	check(w.preview_replacement(row.itemId,inv.character_class,state)==prospective,"purchase preview matches same owned instance")
	check(w.merchant_execute("character-test",req,now).is_empty(),"receipt replay denied")
	model=w.merchant_snapshot("character-test",now)
	check(not model.offers.any(func(o):return o.id==row.id),"purchased stock does not regenerate")
	var sales: Array=model.offers.filter(func(o):return o.itemId==row.itemId and o.action=="sell")
	if sales.is_empty(): quit(1); return
	var sale: Dictionary=sales[0]
	q=Trade.quote(model,sale.id,now)
	req=Trade.intent(model,q,now,w.merchant_receipt())
	check(inv.equip(row.itemId),"equip purchased item")
	check(w.preview(inv.character_class,state)==w._preview_loadout(inv.character_class,state,inv.equipment(),{},{},[]) and w.preview(inv.character_class,state).equipmentCount==1,"equipment swap cache matches fresh evaluation")
	before=w.snapshot()
	check(w.merchant_execute("character-test",req,now).is_empty() and w.snapshot()==before,"stale sale rejected if equipped")
	check(inv.unequip(row.slot),"unequip")
	model=w.merchant_snapshot("character-test",now)
	req=Trade.intent(model,Trade.quote(model,sale.id,now),now,w.merchant_receipt())
	check(w.set_favorite(row.itemId,true) and w.is_favorite(row.itemId),"mark exact owned instance")
	check(w.drop_to_ground(row.itemId).is_empty() and inv.owns(row.itemId),"favorite cannot be dropped")
	before=w.snapshot()
	check(w.merchant_execute("character-test",req,now).is_empty() and w.snapshot()==before,"stale sale blocked after marking favorite")
	check(w.quote("salvage",{"itemId":row.itemId}).is_empty() and w.execute("salvage",{"itemId":row.itemId},"favorite-salvage").is_empty() and w.snapshot()==before,"favorite blocked at quote and commit")
	model=w.merchant_snapshot("character-test",now)
	check(Trade.quote(model,sale.id,now)=={"error":"protected"},"favorite cannot be sold")
	check(w.set_favorite(row.itemId,false) and not w.is_favorite(row.itemId),"explicit unmark")
	model=w.merchant_snapshot("character-test",now)
	req=Trade.intent(model,Trade.quote(model,sale.id,now),now,w.merchant_receipt())
	var gold:=w.wallet_gold()
	check(not w.merchant_execute("character-test",req,now).is_empty() and not inv.owns(row.itemId) and w.wallet_gold()==gold+sale.price,"sale atomic")
	model=w.merchant_snapshot("character-test",now)
	var prior := model.duplicate(true)
	var smith := w.merchant_snapshot("character-test",now,"herrero")
	check(smith.get("merchantId")=="herrero" and smith.offers.any(func(o):return o.action=="buy" and o.slot=="pecho"),"smith has armor")
	check(not smith.offers.any(func(o):return o.action=="buyback" or (o.action=="buy" and o.slot in ["anillo","amuleto"])),"independent buyback and stock")
	for offer in smith.offers:
		if offer.action=="buy" and offer.slot=="botas":
			check(w.Assortment.armored(w.merchant_piece(offer.id,smith.revision)),"real boots require armor affix")
	var stale := Trade.intent(prior,Trade.quote(prior,"buyback:"+row.itemId,now),now,w.merchant_receipt())
	check(not stale.is_empty() and w.merchant_execute("character-test",stale,now).is_empty(),"cannot cross vendors")
	check(w.merchant_snapshot("character-test",now,"unknown").is_empty(),"unknown vendor")
	model=w.merchant_snapshot("character-test",now)
	check(model.offers==prior.offers,"reopen without reroll or loss")
	var back: Array=model.offers.filter(func(o):return o.itemId==row.itemId and o.action=="buyback")
	if back.is_empty(): quit(1); return
	req=Trade.intent(model,Trade.quote(model,back[0].id,now),now,w.merchant_receipt())
	check(not w.merchant_execute("character-test",req,now).is_empty() and inv.owns(row.itemId) and w.wallet_gold()==gold,"reclaim original at exact sale price")
	check(w.merchant_snapshot("other",now).is_empty(),"foreign character blocked")
	model=w.merchant_snapshot("character-test",now)
	var remaining: Array=model.offers.filter(func(o):return o.action=="buy")
	if not remaining.is_empty():
		q=Trade.quote(model,remaining[0].id,now)
		req=Trade.intent(model,q,now,w.merchant_receipt())
		before=w.snapshot()
		check(w.merchant_execute("character-test",req,now+w.MERCHANT_QUOTE_MS).is_empty() and w.snapshot()==before,"expiry denied")
	# Restoring the existing profile shape retains gold, receipts and pieces,
	# but not transient merchant stock or buyback.
	var fresh:=Inventory.new()
	var restored:=Workshop.new()
	check(fresh.configure_loot2(bridge) and fresh.restore_state(inv.export_state()) and restored.enable(fresh,equipment,"merchant-restore") and restored.restore_state(w.snapshot()),"existing save roundtrip")
	check(restored.wallet_gold()==w.wallet_gold() and fresh.bag()==inv.bag(),"restored ownership and gold")
	var gold_before:=w.wallet_gold()
	var ledger_before:Dictionary=w.snapshot()
	var dropped:=w.drop_to_ground(row.itemId)
	check(dropped==original and not inv.owns(row.itemId) and w.wallet_gold()==gold_before,"drop transfers exact original without money")
	check(w.drop_to_ground(row.itemId).is_empty(),"drop cannot replay")
	check(inv.add(dropped) and not inv.add(dropped) and w.snapshot()==ledger_before,"pickup restores same wrapper and ledger")
	print("MERCHANT_AUTHORITY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
