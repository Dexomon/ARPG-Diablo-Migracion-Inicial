extends SceneTree
const View = preload("../../scripts/stash_view/stash_view.gd")
var ui := View.new()
var v := {"characterId":"demo","revision":1,"atRefuge":true,"capacity":24,"inventory":[],"stash":[],"filter":View.Adapter.Filter.default_filter()}
var calls := 0
var errors := 0
func check(ok: bool) -> void:
	if not ok:
		errors += 1
		push_error(str(get_stack()))
func _initialize() -> void:
	run.call_deferred()
func act(cmd:Dictionary)->bool:
	calls += 1
	if calls == 1: return false
	v.stash.append(v.inventory.pop_back())
	v.revision += 1
	return cmd.itemId == "i1"
func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(ui)
	var item := {"ownerId":"demo","equipped":false,"rulesVersion":"2.0-007D.1","id":"i1","name":"Espada","ilvl":3,"affixes":[],"quality":"ordinaria","rarity":"épico","slot":"arma"}
	v.inventory.append(item)
	ui.configure(func(): return v,act)
	ui.toggle()
	for size in [Vector2i(960,540),Vector2i(1280,720)]:
		root.size = size
		await process_frame
		await process_frame
		check(ui.panel.size.x <= size.x and ui.scroll.follow_focus and ui.cancel.has_focus())
	var b:Button = ui.rows.get_child(0).get_child(0).get_child(1)
	check(b.tooltip_text.contains("iLvl"))
	b.pressed.emit()
	ui.submit()
	check(calls==1 and v.inventory.size()==1 and v.stash.is_empty())
	var intent := View.Adapter.plan(v,"i1","bag")
	ui.choose(intent,""); v.revision += 1; ui.submit()
	check(calls==1)
	ui.choose(View.Adapter.plan(v,"i1","bag"),""); ui.submit(); ui.submit()
	check(calls==2 and v.inventory.is_empty() and v.stash.size()==1)
	v.inventory.append(item.duplicate(true))
	check(View.Adapter.authority(v).is_empty())
	v.inventory.clear(); v.characterId="otro"; ui.refresh()
	check(ui.data.is_empty())
	print("stash errors=",errors)
	quit(int(errors!=0))
