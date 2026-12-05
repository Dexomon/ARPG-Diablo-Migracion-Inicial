extends SceneTree
const Stash = preload("../../scripts/stash_view/stash_view.gd")
const Activity = preload("../../scripts/activity_view/activity_view.gd")
const Builds = preload("../../scripts/build_view/build_view.gd")
var errors := 0
var provider := {}
var calls := 0
func check(ok:bool)->void:
	if not ok: errors+=1;push_error(str(get_stack()))
func _initialize()->void:
	run.call_deferred()
func run()->void:
	for script in [Stash,Activity,Builds]:
		var v = script.new()
		root.add_child(v)
		provider={"revision":0,"characterId":"a"}
		v.configure(func():return provider,func(_cmd):calls+=1;return true)
		v.toggle()
		check(v.data.is_empty())
		v.submit()
		check(calls==0)
		v.queue_free()
		await process_frame
	var view := Stash.new()
	root.add_child(view)
	provider={"characterId":"a","revision":1,"capacity":1,"atRefuge":true,"filter":Stash.Adapter.Filter.default_filter(),"inventory":[],"stash":[]}
	var item := {"id":"one","ownerId":"a","equipped":false,"quality":"ordinaria","slot":"arma","rulesVersion":"2.0-007D.1","affixes":[],"ilvl":1,"rarity":"común"}
	provider.inventory.append(item)
	view.configure(func():return provider,func(_cmd):calls+=1;return true)
	view.toggle()
	var cmd := Stash.Adapter.plan(view.data,"one","bag")
	check(not cmd.is_empty())
	view.choose(cmd,"one")
	provider.characterId="b";item.ownerId="b"
	view.submit()
	check(calls==0 and view.data.is_empty())
	provider.characterId="a";item.ownerId="a";item.equipped=true
	check(Stash.Adapter.plan(provider,"one","bag").is_empty())
	item.equipped=false
	provider.stash.append(item.duplicate(true));provider.stash[0].id="two"
	check(Stash.Adapter.plan(provider,"two","stash").is_empty())
	print("integration adversarial failures=",errors)
	quit(int(errors!=0))
