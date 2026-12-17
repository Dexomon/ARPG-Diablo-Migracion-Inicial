extends SceneTree
const Readout = preload("res://scripts/presentation_v2/loot_pickup_readability/ground_readout.gd")
const View = preload("res://scripts/presentation_v2/loot_pickup_readability/ground_label.gd")
class Pickup:
	extends Node3D
	var payload: Dictionary = {}
	var display_name := ""
	var collected := false
	var visible_art := true
	func available()->bool:return not collected
	func visuals_active()->bool:return visible_art
class ChestFixture:
	extends Node3D
	func available()->bool:return true
class Inventory:
	extends RefCounted
	var capacity := 2
	var amount := 2
	func bag_count()->int:return amount
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _piece(parent:Node,id:String,rarity:String)->Pickup:
	var p:=Pickup.new()
	p.payload={"id":id,"testRarity":rarity}
	p.display_name="Pieza "+id
	parent.add_child(p)
	return p
func _identity(piece:Dictionary)->Dictionary:
	return {"id":piece.id,"displayRarity":piece.testRarity}
func _run()->void:
	var zone:=Node3D.new()
	var oldzone:=Node3D.new()
	root.add_child(zone)
	root.add_child(oldzone)
	var a:=_piece(zone,"a","épico")
	var b:=_piece(zone,"b","épico")
	var c:=_piece(zone,"c","legendario")
	var hidden:=_piece(zone,"hidden","común")
	hidden.visible_art=false
	var stale:=_piece(oldzone,"previous","mítico")
	var gone:=_piece(zone,"collected","común")
	gone.collected=true
	var inv:=Inventory.new()
	var nodes:=[a,b,c,a,hidden,stale,gone]
	var ledger:={"queued":2,"pending":1}
	var view:=Readout.inspect(zone,nodes,b,inv,_identity,ledger)
	check(view.visibleCount==3 and view.groups.size()==2,"dedup and grouping")
	check(view.selected.id=="b" and view.bagFull and not view.selected.has("ownerLabel"),"host selection, full inventory, no invented owner")
	check(Readout.caption(view).contains("épico ×2") and Readout.caption(view).contains("Objetos pendientes: 1"),"ground and ledger distinct")
	check(Readout.compact_caption(view).contains("Botín cercano: 3") and Readout.compact_caption(view).contains("épico ×2") and Readout.compact_caption(view).contains("Mochila llena") and not Readout.compact_caption(view).contains("Objetos pendientes:"),"compact summary keeps ground and receipts separate")
	check(hidden.available() and hidden.visible_art==false and a.available() and b.available(),"observer never changes pickups")
	view=Readout.inspect(zone,nodes,hidden,inv,_identity)
	check(view.selected.id=="hidden" and view.visibleCount==3,"interaction selected even if visual off")
	var hidden_only:=Readout.inspect(zone,[hidden],hidden,inv,_identity)
	check(Readout.compact_caption(hidden_only).contains("Botín al alcance") and not Readout.compact_caption(hidden_only).contains("Botín cercano: 0"),"selected cull does not invent visible count")
	var chest:=ChestFixture.new()
	zone.add_child(chest)
	check(Readout.inspect(zone,nodes,chest,inv,_identity).selected.is_empty(),"chest remains outside pickup projection")
	view=Readout.inspect(zone,nodes,stale,inv,_identity)
	check(view.selected.is_empty(),"previous zone selection rejected")
	view=Readout.inspect(zone,[a],a,inv)
	check(view.groups[0].rarity=="Rareza no expuesta","no inferred rarity")
	var owned:=func(piece):return {"id":piece.id,"displayRarity":"épico","ownerLabel":"Equipo activo"}
	view=Readout.inspect(zone,[a],a,inv,owned)
	check(Readout.caption(view).contains("Propietario: Equipo activo"),"explicit host owner only")
	var label:=View.new()
	root.add_child(label)
	label.refresh(view)
	check(label.text.contains("Pieza a") and label.focus_mode==Control.FOCUS_NONE,"noninteractive caption")
	a.queue_free()
	view=Readout.inspect(zone,[a,b,c],a,inv,_identity)
	check(view.selected.is_empty() and view.visibleCount==2,"queued free omitted")
	label.refresh(view)
	check(not label.text.contains("Pieza a"),"stale label cleared")
	var groups:Array=[]
	for i in range(10):groups.append(_piece(zone,"unique"+str(i),"R"+str(i)))
	view=Readout.inspect(zone,groups,null,inv,_identity)
	check(view.groups.size()==8 and view.overflow==2 and view.visibleCount==10,"capped summary, no omitted total")
	check(groups.all(func(p):return p.available()),"all interactions preserved")
	label.refresh_compact(view)
	check(label.visible and label.text.contains("Botín cercano: 10") and label.text.contains("Otros ×2"),"compact refresh preserves overflow")
	label.refresh_compact(Readout.inspect(zone,[],null,inv))
	check(not label.visible and label.text.is_empty(),"full bag alone never shows stale ground loot")
	label.refresh_compact(view)
	label.clear()
	check(label.text.is_empty() and not label.visible,"cleanup")
	label.refresh(view)
	check(label.visible and label.text.contains("Otros objetos visibles ×2"),"full readout reopens after clear")
	label.free()
	zone.free()
	oldzone.free()
	print("GODOT-131D: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
