extends SceneTree
const Layout = preload("res://scripts/presentation_v2/pilot_inventory_layout/compact_layout.gd")
const Filter = preload("res://scripts/stash_core/filter_rules.gd")
class InventoryFixture:
	extends RefCounted
	var capacity := 60
	var pieces: Array = []
	var worn: Dictionary = {}
	var comparisons := 0
	func mode()->String:return "loot2"
	func bag()->Array:return pieces
	func equipment()->Dictionary:return worn
	func compare(id:String)->Dictionary:
		comparisons += 1
		if id != "a":return {"available":false,"reason":"no elegible"}
		return {"available":true,"metrics":[{"name":"DPS básico","old":10.0,"new":12.0},{"name":"Vida máxima","old":99.0,"new":99.0},{"name":"Resistencia","old":0.0,"new":5.0},{"name":"Armadura","old":8.0,"new":7.0}]}
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _piece(id:String,slot:String,base:String,rarity:String)->Dictionary:
	return {"id":id,"slot":slot,"baseId":base,"rarity":rarity,"quality":"ordinaria","affixes":[],"ilvl":10,"rulesVersion":"2.0-007D.1"}
func _run()->void:
	var inv := InventoryFixture.new()
	inv.pieces = [_piece("a","arma","hacha","épico"),_piece("b","arma","daga","común"),_piece("c","casco","casco","legendario")]
	inv.worn = {"arma":_piece("d","arma","mandoble","común")}
	var before := inv.pieces.duplicate(true)
	var rules := Filter.default_filter()
	var result := Layout.view(inv,rules,"","a",inv.compare)
	check(result.visible.size()==3 and result.total==3 and result.capacity==60 and result.equipment==inv.worn,"full snapshot")
	check(result.comparison.metrics[0].old==10.0 and result.comparison.metrics[2].old==0.0 and result.comparison.metrics[3].new==7.0,"verbatim canonical metrics")
	check(inv.comparisons==1,"provider called only for selection")
	rules.slots=["arma"]
	result=Layout.view(inv,rules,"hacha","a",inv.compare)
	check(result.visible.size()==1 and result.selection.id=="a","slot and confirmed baseId")
	result=Layout.view(inv,rules,"daga","a",inv.compare)
	check(result.selection.is_empty() and result.comparison.is_empty() and inv.comparisons==2,"hidden selection cleared without quote")
	rules.minRarity="épico"
	check(Layout.view(inv,rules,"daga").visible.is_empty(),"real filter rules rarity")
	result=Layout.view(inv,Filter.default_filter(),"","b",inv.compare)
	check(not result.comparison.available and result.comparison.reason=="no elegible","unavailable reason")
	result.visible[0].id="changed"
	check(inv.pieces==before,"no mutation of ownership")
	check(not Layout.view(inv,{}).available and not Layout.view(null,{}).available,"invalid or absent")
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var grid := GridContainer.new()
	scroll.add_child(grid)
	grid.add_theme_constant_override("h_separation",5)
	for i in range(60):
		var button := Button.new()
		button.custom_minimum_size=Vector2(52,57)
		button.set_meta("id","piece-"+str(i))
		grid.add_child(button)
	await process_frame
	var sample := grid.get_child(3) as Button
	sample.grab_focus()
	for width in [344.0,270.0,180.0,105.0]:
		var fit := Layout.fit_bag(grid,scroll,6,width)
		await process_frame
		scroll.size=Vector2(width,200)
		await process_frame
		check(fit.available and fit.fits and fit.columns==grid.columns and fit.requiredWidth<=width+0.01 and scroll.size.x<=width+0.01,"fits width %s" % width)
		check(grid.get_child_count()==60 and grid.get_child(3)==sample and sample.get_meta("id")=="piece-3","children preserved")
	check(root.gui_get_focus_owner()==sample,"keyboard focus preserved")
	check(Layout.columns_for(20.0,52.0,5.0,12.0)==1,"narrow fallback")
	check(Layout.columns_for(NAN,52.0,5.0,12.0)==1,"invalid geometry")
	scroll.free()
	print("GODOT-130D: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
