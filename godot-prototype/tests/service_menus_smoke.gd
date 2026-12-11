extends SceneTree
const Workshop=preload("res://scripts/workshop/workshop_authority.gd")
const Inventory=preload("res://scripts/items/inventory.gd")
const Equipment=preload("res://scripts/integration/equipment_stats.gd")
const Bridge=preload("res://scripts/integration/loot_bridge.gd")
const Smith=preload("res://scripts/ui/artisan_panel.gd")
const Jeweler=preload("res://scripts/ui/socket_panel.gd")
const Merchant=preload("res://scripts/ui/merchant_panel.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var loot:=Bridge.new()
	var stats:=Equipment.new()
	var inv:=Inventory.new()
	var authority:=Workshop.new()
	if not loot.enable() or not stats.enable(loot) or not inv.configure_loot2(loot) or not authority.enable(inv,stats,"service-test"):
		push_error("Requires canonical dependencies");quit(1);return
	var vendor:=Merchant.new()
	vendor.authority=authority
	vendor.character_id="test-character"
	vendor.allowed=func():return true
	vendor.compare_provider=func(offer_id,revision):
		var state:Dictionary={"level":1,"paragonRank":0}
		var old:Dictionary=authority.preview(inv.character_class,state)
		var next:Dictionary=authority.preview_merchant(offer_id,revision,inv.character_class,state)
		return {"available":not next.is_empty(),"current":"Ranura vacía","metrics":[{"name":"Vida máxima","old":old.effective.health,"new":next.get("effective",{}).get("health",0)}]}
	root.add_child(vendor)
	vendor.toggle()
	# Project scales canvas to a 1280x720 logical viewport by default.
	# Disable that scaling for an actual 1112x632 logical layout regression.
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size=Vector2i.ZERO
	root.size=Vector2i(1112,632)
	await process_frame
	await process_frame
	var viewport_size:Vector2=root.get_visible_rect().size
	print("MERCHANT_LAYOUT: window=",root.size," viewport=",viewport_size," panel=",vendor.panel.size," min=",vendor.panel.get_combined_minimum_size())
	check(viewport_size==Vector2(1112,632),"test viewport is the reported size")
	check(vendor.panel.size.x<=viewport_size.x and vendor.panel.size.y<=viewport_size.y,"merchant fits reported viewport")
	check(vendor._view.confirm.get_global_rect().end.y<=vendor.panel.get_global_rect().end.y,"confirm visible inside panel")
	check(vendor._view.offers.size.y>=64 and vendor._view.offers.icon_mode==ItemList.ICON_MODE_LEFT,"readable full width rows")
	check(vendor.panel.visible and vendor._view._tabs.size()==3 and vendor._view.offers.item_count>0,"merchant grid and visible tabs")
	if vendor._view.offers.item_count==0:quit(1);return
	var all_count:int=vendor._view.offers.item_count
	check(vendor._view._offer_counts[""]==all_count and vendor._view._slot_buttons[0].text=="Todos (%d)"%all_count,"category counters from live offers")
	check(vendor._view._bag_summary.get("capacity")==inv.capacity and vendor._view._bag_summary.get("used")==0,"bag summary from live capacity")
	vendor._view.search.text="__no_such_offer__"
	vendor._view._list()
	check(vendor._view.offers.item_count==0 and vendor._view.confirm.disabled and vendor._view.details.text.contains("No hay"),"empty search clears quote and explains result")
	vendor._view.search.text=""
	vendor._view._list()
	vendor._view._set_slot(1)
	check(vendor._view.offers.item_count>0 and vendor._view.offers.item_count<all_count and vendor._view._slot_buttons.size()==8,"visible item-type tabs filter offers")
	vendor._view._set_slot(0)
	check(vendor._view.offers.item_count==all_count,"all categories restored")
	vendor._view.offers.select(0)
	vendor._view._select(0)
	check(vendor._view.comparison.get_child_count()>=3,"buy preview displays equipment comparison")
	check(vendor._view.comparison.get_child(2) is HBoxContainer,"live comparison uses icon and numeric row")
	var before_gold:=authority.wallet_gold()
	var cost:int=vendor._view.preview.get("price",0)
	vendor._view._confirm()
	check(cost>0 and authority.wallet_gold()==before_gold-cost and inv.bag().size()==1,"merchant authority purchase")
	check(vendor._view.backpack.item_count==1,"backpack reflects real purchased item")
	check(vendor._view._bag_summary.get("used")==1 and vendor._view._bag_summary.get("free")==inv.capacity-1,"capacity updates after real purchase")
	var item:Dictionary=inv.bag()[0]
	check(authority.set_favorite(item.id,true),"protect purchased item")
	vendor._refresh()
	vendor._view._select_bag(0)
	check(vendor._view.mode.selected==1 and vendor._view.confirm.disabled,"click protected backpack item blocks sale")
	vendor.toggle()
	var smith:=Smith.new()
	smith.authority=authority
	smith.inventory=inv
	root.add_child(smith)
	smith.toggle()
	check(smith._list.item_count==7 and smith._mode==0,"smith category grid")
	smith._set_mode(1)
	check(smith._list.item_count==1 and smith._confirm.disabled,"favorite cannot be recycled")
	smith.toggle()
	var jewel:=Jeweler.new()
	jewel.authority=authority
	jewel.inventory=inv
	root.add_child(jewel)
	jewel.toggle()
	jewel._show_page(1)
	var page=jewel._pages[1]
	var choice:=-1
	for i in page.items.item_count:
		if page.items.get_item_metadata(i).fields.gemIds.size()==3:choice=i;break
	check(choice>=0,"three equal gems grouped")
	if choice>=0:
		var before:Dictionary=authority.snapshot()
		page._select(choice)
		check(not page.confirm.disabled and authority.snapshot()==before,"quote does not mutate")
		page._commit()
		check(authority.snapshot().shop.loose.size()==2 and authority.snapshot().shop.loose.any(func(g):return g.rank==2),"combine uses real gems and wallet")
	jewel._show_page(2)
	check(jewel._pages[2].visible and not jewel.view.visible,"operation tabs exclusive")
	print("SERVICE_MENUS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
