extends SceneTree
const View := preload("res://scripts/collection_view/collection.gd")
const Catalog := preload("res://scripts/collection_core/catalog.gd")
const State := preload("res://scripts/collection_core/state.gd")
const Assets := preload("res://scripts/asset_core/asset_catalog.gd")
var checks:=0
var failed:=0
var current: Variant={}
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func provide() -> Variant:
	return current
func _initialize() -> void:
	call_deferred("run")
func pick(option: OptionButton,index: int) -> void:
	option.select(index)
	option.item_selected.emit(index)
func run() -> void:
	var v:=View.new()
	root.add_child(v)
	var all:=Catalog.list_entries("all")
	var best:=Catalog.list_entries("bestiary")
	var with_model: Dictionary={}
	var without_model: Dictionary={}
	for e in best:
		var asset:=Assets.creature_asset(e.targetId)
		if asset.available and with_model.is_empty():
			with_model=e
		if not asset.available and without_model.is_empty():
			without_model=e
	current=State.empty("hero")
	var before: Dictionary=current.duplicate(true)
	v.configure(provide)
	check(v.toggle(),"open")
	await process_frame
	var table: ItemList=v.panel.find_child("Entries",true,false)
	var categories: OptionButton=v.panel.find_child("Categories",true,false)
	var filter: OptionButton=v.panel.find_child("Filter",true,false)
	var search: LineEdit=v.panel.find_child("Search",true,false)
	var detail: Label=v.panel.find_child("DetailTitle",true,false)
	var art: Label=v.panel.find_child("ArtworkStatus",true,false)
	var preview: SubViewportContainer=v.panel.find_child("ModelPreview",true,false)
	check(table.item_count==153,"all entries")
	for i in range(7):
		pick(categories,i)
		check(table.item_count==[153,79,40,5,15,6,8][i],"category count")
	pick(categories,1)
	check(table.item_count==79,"bestiary count")
	for i in range(table.item_count):
		check(table.get_item_text(i)=="Entrada sin descubrir","unknown label")
		table.item_selected.emit(i)
		check(detail.text=="Entrada sin descubrir" and art.text=="Ilustración oculta" and not preview.has_model(),"no spoiler")
	pick(filter,1)
	check(table.item_count==0,"no discovered")
	pick(filter,2)
	check(table.item_count==79,"all unknown")
	search.text=with_model.name
	search.text_changed.emit(search.text)
	check(table.item_count==0,"no hidden search")
	search.text=""
	search.text_changed.emit("")
	check(current==before,"no mutation")
	# Authoritative test fixture built through COLLECTION_API, not manufactured unlocks.
	var state:=State.empty("hero")
	var authority: Dictionary={"characterId":"hero","activeCharacterId":"hero","events":{}}
	var Creatures=load("res://scripts/encounter_core/creature_catalog.gd")
	for entry in [with_model,without_model]:
		var event: Dictionary={"id":"event-"+str(state.revision),"kind":"defeat","targetId":entry.targetId,"count":1}
		authority.events[event.id]={"event":event,"occurrenceId":"occ-"+event.id,"archetype":Creatures.get_creature(entry.targetId).archetypes[0]}
		state=State.apply(state,event,authority)
		check(not state.is_empty(),"valid state progression fixture")
	current=state
	before=state.duplicate(true)
	v.refresh()
	pick(filter,1)
	check(table.item_count==2,"two discovered")
	for i in range(table.item_count):
		table.item_selected.emit(i)
		check(detail.text==table.get_item_text(i),"detail name")
		if detail.text==with_model.name:
			check(preview.has_model() and art.text.begins_with("Modelo original"),"original preview")
		else:
			check(not preview.has_model() and art.text.begins_with("Sin modelo"),"placeholder")
	pick(filter,2)
	check(table.item_count==77 and not preview.has_model(),"filtered no model")
	pick(filter,0)
	search.text=without_model.name
	search.text_changed.emit(search.text)
	check(table.item_count>=1 and table.item_count<=2,"search discovered only")
	search.text=""
	search.text_changed.emit("")
	check(current==before,"immutable state")
	for size_ in [Vector2i(960,540),Vector2i(1280,720)]:
		root.content_scale_size=Vector2i.ZERO
		root.size=size_
		await process_frame
		await process_frame
		var rect: Rect2=v.panel.get_global_rect()
		check(rect.end.x<=size_.x and rect.end.y<=size_.y and rect.size.x>500 and rect.size.y>300,"panel fits")
		check(table.size.x>100 and table.size.y>100,"list usable")
	# Projection: retain only trusted known entry; never infer omitted unlock.
	var partial:=state.duplicate(true)
	partial.erase("receipts")
	partial.unlocked=[without_model.id]
	current=partial
	v.refresh()
	pick(filter,1)
	check(table.item_count==1 and table.get_item_text(0)==without_model.name,"partial")
	var invalids: Array=[null,{},[],{"unlocked":[with_model.id]}]
	var bad:=state.duplicate(true);bad.unlocked.append("bestiary/fake");invalids.append(bad)
	bad=state.duplicate(true);bad.counts.clear();invalids.append(bad)
	bad=state.duplicate(true);bad.unlocked.append(bad.unlocked[0]);invalids.append(bad)
	bad=state.duplicate(true);bad.counts["defeat/all"]=1.0;invalids.append(bad)
	for data in invalids:
		current=data
		v.refresh()
		check(table.item_count==0 and not preview.has_model(),"invalid hidden")
		pick(filter,0)
		check(table.item_count==79 and table.get_item_text(0)=="Entrada sin descubrir","invalid no leak")
		pick(filter,1)
	# All 79 entries through authoritative events; verify all asset associations.
	for entry in best:
		if entry.id in state.unlocked:
			continue
		var event: Dictionary={"id":"event-"+str(state.revision),"kind":"defeat","targetId":entry.targetId,"count":1}
		authority.events[event.id]={"event":event,"occurrenceId":"occ-"+event.id,"archetype":Creatures.get_creature(entry.targetId).archetypes[0]}
		state=State.apply(state,event,authority)
		check(not state.is_empty(),"roster event")
	current=state
	before=state.duplicate(true)
	v.refresh()
	pick(filter,1)
	check(table.item_count==79,"all discovered")
	var loaded:=0
	var missing:=0
	for i in range(table.item_count):
		table.item_selected.emit(i)
		var expected:=Assets.creature_asset(best[i].targetId)
		check(detail.text==best[i].name,"roster canonical order")
		check(preview.has_model()==expected.available,"asset or explicit fallback")
		if preview.has_model():
			loaded+=1
		else:
			missing+=1
	check(loaded==21 and missing==58,"21 associated, 58 fallback")
	check(current==before,"all roster no mutation")
	root.get_tree().paused=true
	check(not v.toggle() and root.get_tree().paused and not preview.has_model(),"close no pause and clears art")
	check(v.toggle() and root.get_tree().paused,"open paused")
	root.get_tree().paused=false
	v.free()
	await process_frame
	print("COLLECTION_VIEW: ",checks-failed,"/",checks)
	quit(int(failed>0))
