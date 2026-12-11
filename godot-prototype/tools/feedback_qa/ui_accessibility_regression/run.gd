extends SceneTree
const Merch=preload("res://scripts/presentation_v2/ui_accessibility_regression/merchant_safe.gd")
const Streak=preload("res://scripts/presentation_v2/ui_accessibility_regression/streak_safe.gd")
const Card=preload("res://scripts/presentation_v2/inventory_detail_kit/detail_card.gd")
const Artisan=preload("res://scripts/presentation_v2/ui_accessibility_regression/artisan_safe.gd")
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const ROOT="res://assets/edran_ui_accessibility_regression_v2/"
func _initialize()->void:
	call_deferred("_run")
func _fixture_card()->Dictionary:
	var f:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_inventory_detail_kit_v2/fixture.json"))
	for k in ["revision","requiredLevel","ilvl","maxSockets"]: f[k]=int(f[k])
	f.price.amount=int(f.price.amount)
	for s in f.sockets:
		if s is Dictionary: s.rank=int(s.rank)
	return f
func _fixture_artisan()->Dictionary:
	var f:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_artisan_responsive_v2/fixture.json"))
	f.revision=int(f.revision)
	for r in f.recipes:
		for m in r.materials:
			m.required=int(m.required)
			if m.owned!=null: m.owned=int(m.owned)
		if r.has("target"): r.target.index=int(r.target.index)
	return f
func _labels(n:Node)->Array[Label]:
	var rows:Array[Label]=[]
	if n is Label and n.visible: rows.append(n)
	for c in n.get_children(): rows.append_array(_labels(c))
	return rows
func _focusables(n:Node)->Array[Control]:
	var rows:Array[Control]=[]
	if n is Control and n.is_visible_in_tree() and n.focus_mode==Control.FOCUS_ALL and (not n is BaseButton or not n.disabled): rows.append(n)
	for c in n.get_children(): rows.append_array(_focusables(c))
	return rows
func _check_geometry(view:Control,bounds:Rect2)->Array[String]:
	var issues:Array[String]=[]
	if not bounds.grow(1).encloses(view.get_global_rect()): issues.append("view_overflow")
	for label in _labels(view):
		if label.get_visible_line_count()<label.get_line_count(): issues.append("label_clip:"+label.text.left(48))
		var ancestor:Node=label.get_parent()
		while ancestor!=null and ancestor!=view:
			if ancestor is ScrollContainer:
				# Vertical scroll is allowed; horizontal clipping is not.
				var r:Rect2=ancestor.get_global_rect()
				var lr:=label.get_global_rect()
				if lr.position.x<r.position.x-1 or lr.end.x>r.end.x+1: issues.append("horizontal_clip:"+label.text.left(48))
				break
			ancestor=ancestor.get_parent()
	return issues
func _key_focus(vp:SubViewport,view:Control)->Dictionary:
	var rows:=_focusables(view)
	if rows.is_empty(): return {"applicable":false,"ok":true}
	var first:Control=rows[0]
	first.grab_focus()
	await process_frame
	var before:=vp.gui_get_focus_owner()
	var key:=InputEventKey.new()
	key.keycode=KEY_TAB
	key.pressed=true
	vp.push_input(key,true)
	key=InputEventKey.new()
	key.keycode=KEY_TAB
	key.pressed=false
	vp.push_input(key,true)
	await process_frame
	var after:=vp.gui_get_focus_owner()
	return {"applicable":true,"ok":before==first and after!=null and (after!=before or rows.size()==1) and (after==view or view.is_ancestor_of(after)),"focusable":rows.size(),"before":str(before.name) if before!=null else "","after":str(after.name) if after!=null else ""}
func _run()->void:
	var matrix:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"matrix.json"))
	var results:Array=[]
	var all_ok:=true
	for resolution in matrix.viewports:
		for preset in matrix.presets:
			for kind in matrix.views:
				var vp:=SubViewport.new()
				vp.size=Vector2i(resolution[0],resolution[1])
				vp.gui_disable_input=false
				root.add_child(vp)
				var v:Control
				match kind:
					"merchant": v=Merch.new()
					"streak": v=Streak.new()
					"inventory": v=Card.new()
					"artisan": v=Artisan.new()
				vp.add_child(v)
				v.position=Vector2.ZERO
				v.size=Vector2(vp.size)
				var issues:Array[String]=[]
				var status:bool=v.preset(preset)
				if not status: issues.append("preset")
				match kind:
					"merchant":
						var f:Dictionary=v.fixture()
						f.model.bagUsed=60
						f.model.bagCapacity=60
						if not v.configure(f.model,f.extras,f.comparisons) or not v.choose(1,0) or not v.select("fixture/sell/59"): issues.append("fixture")
						if not v._capacity.text.contains("60/60"): issues.append("capacity_confirmed")
						f.model.erase("bagUsed")
						f.model.erase("bagCapacity")
						if not v.configure(f.model,f.extras,f.comparisons) or not v._capacity.text.contains("ocupación no informada"): issues.append("capacity_unknown")
						var metrics:=UX.comparison(f.comparisons["fixture/sell/59"])
						for row in metrics.get("rows",[]):
							if not _labels(v).any(func(l):return l.text.contains(row.name) and l.text.contains(row.changeText)): issues.append("comparison:"+row.name)
					"streak":
						if not v.consume({"confirmed":true,"visitId":"fixture","sequence":0,"count":9999999,"remaining":4.5,"multiplier":3.75}): issues.append("fixture")
					"inventory":
						var f:=_fixture_card()
						if not v.configure(f): issues.append("fixture")
						var tip:String=v.tooltip_text_for(f)
						if not tip.contains(f.name) or not tip.contains(f.affixes[-1].label): issues.append("full_tooltip")
						for m in f.comparison.metrics:
							if not tip.contains(m.name): issues.append("comparison:"+m.name)
					"artisan":
						var f:=_fixture_artisan()
						f.recipes[0].materials=[]
						if not v.configure(f) or not v.select("forge/arma"): issues.append("fixture")
						if not _labels(v).any(func(l):return l.text.contains("Materiales no confirmados")): issues.append("empty_materials")
						if not v.choose("Joyería") or not v.select("jewel/insert"): issues.append("equipped_target")
				await process_frame
				await process_frame
				issues.append_array(_check_geometry(v,Rect2(Vector2.ZERO,Vector2(vp.size))))
				if kind=="merchant":
					var info:Dictionary=v.inspection()
					if not info.footerDisabled or info.left.end.y>info.footer.position.y+1 or info.right.end.y>info.footer.position.y+1: issues.append("footer")
				if kind=="artisan":
					var info:Dictionary=v.inspection()
					if not info.footerDisabled or info.detail.end.y>info.footer.position.y+1: issues.append("footer")
				var focus:=await _key_focus(vp,v)
				if not focus.ok: issues.append("keyboard_focus")
				results.append({"view":kind,"size":resolution,"preset":preset,"issues":issues,"focus":focus})
				all_ok=all_ok and issues.is_empty()
				vp.free()
				await process_frame
	var directory:="user://feedback_qa"
	DirAccess.make_dir_recursive_absolute(directory)
	var f:=FileAccess.open(directory+"/edran-ui-regression-v2.json",FileAccess.WRITE)
	if f!=null:
		f.store_string(JSON.stringify({"headless":DisplayServer.get_name()=="headless","results":results,"valid":all_ok},"\t"))
		f.close()
	print("UI_REGRESSION valid=",all_ok," cases=",results.size())
	quit(0 if all_ok and f!=null else 1)
