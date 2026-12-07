extends SceneTree
## Run with --no-save in a fresh isolated XDG data home. Tests imported textures
## rather than claiming that a missing file or a distinct path is distinct art.
const Symbols=preload("res://scripts/ui/item_symbols.gd")
const Catalog=preload("res://loot/catalog.gd")
const Resonance=preload("res://loot/resonance_catalog.gd")
const Gems=preload("res://loot/gem_rules.gd")
const Wallet=preload("res://loot/gem_workshop.gd")
const Economy=preload("res://loot/economy_history.gd")
const Loot=preload("res://loot/api.gd")
const Pickup=preload("res://scripts/items/pickup.gd")
var checks:=0
var failures:=0
func check(ok:bool,caption:String)->void:
	checks+=1
	if ok: print("PASS: "+caption)
	else:
		failures+=1
		push_error("FAIL: "+caption)
func _initialize()->void: call_deferred("_run")
func _settle()->void:
	for i in 3: await process_frame
func _hash(texture:Texture2D)->String:
	if texture==null: return ""
	return texture.get_image().get_data().hex_encode().sha256_text()
func _run()->void:
	if not "--no-save" in OS.get_cmdline_user_args():
		quit(2); return
	var symbols=Symbols.new()
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Symbols.ART_ROOT+"manifest.json"))
	var used:Dictionary={}
	var images:Dictionary={}
	var expected:Dictionary={}
	for b in Catalog.BASES:
		var key:String="base_"+b.id
		expected[key]=true
		check(symbols.item_icon({"baseId":b.id,"slot":b.slot})==Symbols._art(key),"base item routes to "+key)
		check(symbols.item_icon({"base_id":b.id})==Symbols._art(key),"demo item routes to "+key)
	for u in Resonance.UNIQUES:
		var power_key:String="power_"+u.id
		expected[power_key]=true
		check(symbols.power_icon(u.id)==Symbols._art(power_key),"power "+u.id)
		for b in Catalog.BASES:
			if u.slot!=b.slot or (u.cls!=null and u.cls not in b.classes): continue
			var key:String="unique_"+u.id+"_"+b.id
			expected[key]=true
			check(symbols.item_icon({"baseId":b.id,"slot":b.slot},{"unique":u})==Symbols._art(key),"unique variant "+key)
	for set_info in Resonance.SETS:
		for slot in set_info.slots:
			var key:String="set_"+set_info.id+"_"+slot
			expected[key]=true
			check(symbols.item_icon({"baseId":slot,"slot":slot},{"set":{"setId":set_info.id,"slot":slot}})==Symbols._art(key),"set piece "+key)
	for gem in Gems.ORDINARY.keys()+Gems.LEGENDARY.keys():
		var key:String="gem_"+gem
		expected[key]=true
		check(symbols.gem_icon({"type":gem})==Symbols._art(key),"gem "+gem)
	for currency in Wallet.CURRENCIES+Economy.MATERIALS+["potion"]:
		var key:String="resource_"+currency
		expected[key]=true
		check(symbols.resource_icon(currency)==Symbols._art(key),"resource "+currency)
	check(data.files.size()==160 and data.files.keys().all(func(k):return expected.has(k)) and expected.size()==160,"all 160 asset keys equal real finite catalogs")
	for key in expected:
		var path:String=Symbols.ART_ROOT+key+".svg"
		check(FileAccess.get_sha256(path)==data.files.get(key),"actual source digest "+key)
		var tex:Texture2D=Symbols._art(key)
		var signature:=_hash(tex)
		check(tex!=null and tex.get_size()==Vector2(128,128) and not used.has(signature) and not signature.is_empty(),"distinct imported raster "+key)
		used[signature]=true
		images[key]=tex
		check(is_same(tex,Symbols._art(key)),"texture reused "+key)
	check(used.size()==160,"160 visually distinct full rasters")
	check(symbols.item_icon({})==null,"empty item does not show fake image")
	check(symbols.gem_icon({"type":"../base_arco"})==null and symbols.power_icon("unknown")==null,"unknown keys cannot traverse or load an arbitrary asset")
	check(symbols.item_icon({"baseId":"arco","slot":"arma"},{"unique":{"id":"vigilia","slot":"casco"}})==images.base_arco,"invalid identity falls back to actual base")
	var arena=load("res://scenes/refuge_start.tscn").instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	var inv=arena.inventory
	var original:Dictionary={}
	var generated:Dictionary={}
	for seed in 300:
		var item:Dictionary=arena.loot_bridge.generate(arena._context("item-art-bag","alijo",1),seed,0)
		if inv.add(item):
			generated=item
			break
	check(not generated.is_empty(),"actual generated bag item")
	if generated.is_empty(): quit(1); return
	var unique_item:Dictionary={}
	var set_item:Dictionary={}
	var context:Dictionary=arena._context("item-art-identity","jefe",70)
	context.playerLevel=70
	context.difficultyIndex=3
	for seed in 4096:
		var item:=Loot.generate(context,seed,seed)
		var identity:Dictionary=arena.workshop.identity(item)
		if unique_item.is_empty() and identity.get("unique") is Dictionary:
			unique_item=item
		if set_item.is_empty() and identity.get("set") is Dictionary:
			set_item=item
		if not unique_item.is_empty() and not set_item.is_empty(): break
	check(not unique_item.is_empty() and not set_item.is_empty(),"generated unique and set with verified authority identities")
	if unique_item.is_empty() or set_item.is_empty(): quit(1); return
	check(inv.add(unique_item) and inv.add(set_item),"real unique and set items in bag")
	for item in [unique_item,set_item]:
		var identity:Dictionary=arena.workshop.identity(item)
		check(symbols.item_icon(item,identity)!=symbols.item_icon(item),"real identity uses distinct variant "+item.id)
	var initial_equipment:Dictionary=inv.equipment()
	var initial_bag:Array=inv.bag()
	var inv_panel=arena.inventory_panel
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	for dimensions in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size=dimensions
		arena._toggle_menu(inv_panel)
		await _settle()
		var viewport:=root.get_visible_rect()
		check(viewport.encloses(inv_panel.panel.get_global_rect()),"inventory panel fits "+str(dimensions))
		var bag_index:int=-1
		for i in inv_panel.bag_list.item_count:
			if inv_panel.bag_list.get_item_metadata(i)==generated.id: bag_index=i; break
		check(bag_index>=0,"live bag row by ID")
		if bag_index<0: quit(1); return
		var tile:Button=inv_panel._bag_grid.get_child(bag_index)
		var meta:Dictionary=arena.workshop.identity(generated)
		check(tile.icon==symbols.item_icon(generated,meta) and tile.text.is_empty(),"actual bag tile uses illustration")
		var tile_icon:Texture2D=tile.icon
		tile.pressed.emit()
		await _settle()
		check(inv_panel._item_art.visible and inv_panel._item_art.texture==tile_icon,"selected item enlarged exact same asset")
		check(inv_panel.panel.get_global_rect().encloses(inv_panel._item_art.get_global_rect()) and inv_panel.panel.get_global_rect().encloses(inv_panel._equip_button.get_global_rect()),"preview and equip CTA fit "+str(dimensions))
		check(inv_panel.panel.get_global_rect().encloses(inv_panel._bag_grid.get_global_rect()),"bag fits "+str(dimensions))
		for item in [unique_item,set_item]:
			var identity:Dictionary=arena.workshop.identity(item)
			var label_text:String=identity.unique.name if identity.unique!=null else identity.set.name
			inv_panel._search.text=label_text
			inv_panel._search.text_changed.emit(label_text)
			await _settle()
			check(inv_panel.bag_list.item_count==1 and inv_panel.bag_list.get_item_metadata(0)==item.id and inv_panel._bag_grid.get_child(0).icon==symbols.item_icon(item,identity),"search verified identity and correct art")
			inv_panel._bag_grid.get_child(0).pressed.emit()
			await _settle()
			check(inv_panel._item_art.texture==symbols.item_icon(item,identity) and inv_panel._item_name.text.contains(label_text),"detail identity and art")
			check(inv_panel.panel.get_global_rect().encloses(inv_panel._equip_button.get_global_rect()),"named item CTA fits")
			inv_panel._search.text=""
			inv_panel._search.text_changed.emit("")
			await _settle()
		for i in inv_panel.SLOTS.size():
			var slot:String=inv_panel.SLOTS[i]
			if initial_equipment.has(slot):
				var item:Dictionary=initial_equipment[slot]
				check(inv_panel._gear_grid.get_child(i).icon==symbols.item_icon(item,arena.workshop.identity(item)),"gear art "+slot)
		check(inv.bag()==initial_bag and inv.equipment()==initial_equipment,"view does not mutate item ownership")
		arena._close_panels()
		arena._toggle_menu(arena.workshop_panel)
		await _settle()
		var w=arena.workshop_panel
		var state:Dictionary=arena.workshop.snapshot()
		for i in w.pieces.item_count:
			var id:String=w.pieces.get_item_metadata(i)
			var row:Dictionary=state.shop.items.filter(func(x):return x.original.id==id)[0].original
			check(w.pieces.get_item_icon(i)==symbols.item_icon(row,arena.workshop.identity(row)),"workshop piece exact image")
		for i in w.gems.item_count:
			var id:String=w.gems.get_item_metadata(i)
			var gem:Dictionary=state.shop.loose.filter(func(x):return x.id==id)[0]
			check(w.gems.get_item_icon(i)==symbols.gem_icon(gem),"workshop loose gem exact image")
		for key in w._wallet_icons:
			check(w._wallet_icons[key].texture==symbols.resource_icon(key) and w._wallet_values[key].text==str(state.shop.wallet[key] if key in ["gold","dust"] else state.economy.stock[key]),"wallet real image and value "+key)
			check(w.panel.get_global_rect().encloses(w._wallet_icons[key].get_global_rect()),"wallet icon within panel")
		for key in w._catalyst_icons:
			check(w._catalyst_icons[key].texture==symbols.resource_icon(key) and w._catalyst_values[key].text==str(state.shop.wallet.get(key,0)),"catalyst actual wallet "+key)
		check(w.panel.get_global_rect().encloses(w.confirm.get_global_rect()),"purchase confirmation stays visible")
		arena._close_panels()
		arena._toggle_menu(arena.cube_panel)
		await _settle()
		var cube=arena.cube_panel
		for i in cube.powers.item_count:
			check(cube.powers.get_item_icon(i)==symbols.power_icon(cube.powers.get_item_metadata(i)),"cube power exact catalog image")
		for i in cube.pieces.item_count:
			var id:String=cube.pieces.get_item_metadata(i)
			var row:Dictionary=state.shop.items.filter(func(x):return x.original.id==id)[0].original
			check(cube.pieces.get_item_icon(i)==symbols.item_icon(row,arena.workshop.identity(row)),"cube piece exact asset")
		check(cube.panel.get_global_rect().encloses(cube._confirm.get_global_rect()),"cube confirm stays visible")
		arena._close_panels()
	arena._refresh_hud()
	check(arena.hud._icons[7].texture==symbols.resource_icon("potion"),"potion HUD illustration")
	var pickup=Pickup.new()
	pickup.payload=generated
	pickup.art_identity=arena.workshop.identity(generated)
	pickup.display_name=inv.label_for(generated)
	arena._zone.add_child(pickup)
	pickup.global_position=Vector3(0,0,0)
	await _settle()
	check(pickup.art!=null and pickup.art.texture==symbols.item_icon(generated,pickup.art_identity) and pickup.available(),"drop billboard uses same item art, no collection mutation")
	pickup.queue_free()
	check(inv.bag()==initial_bag and inv.equipment()==initial_equipment,"all views preserve authority")
	print("ITEM_ART: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
