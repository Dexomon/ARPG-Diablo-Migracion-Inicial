extends SceneTree
const Pickup=preload("res://scripts/items/pickup.gd")
const Item=preload("res://scripts/items/item.gd")
const Catalog=preload("res://scripts/items/catalog.gd")
class Bag:
	extends RefCounted
	var allowed:=false
	var items:Array[Dictionary]=[]
	func add(piece:Dictionary)->bool:
		if not allowed:return false
		items.append(piece.duplicate(true))
		return true
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var zone:=Node3D.new()
	root.add_child(zone)
	zone.position=Vector3(100,0,25)
	var piece:=Item.make("pickup/smoke",Catalog.ids()[0],1)
	var pickup:=Pickup.new()
	pickup.payload=piece
	pickup.display_name="Pieza de prueba"
	pickup.initial_visuals=false
	pickup.position=Vector3(45,0,0)
	zone.add_child(pickup)
	var origin:=zone.global_position
	check(pickup.available() and pickup.is_in_group("interactables"),"distant item remains available")
	check(pickup.is_in_group("ground_pickups") and pickup.get_child_count()==0,"distant spawn allocates no visuals")
	pickup.update_presentation(origin)
	check(pickup.get_child_count()==0,"outside radius remains lazy")
	pickup.update_presentation(origin+Vector3(20,0,0))
	check(pickup.visuals_active() and pickup.get_child_count()==1,"near origin builds visuals")
	var visual:=pickup.get_child(0)
	pickup.update_presentation(origin+Vector3(17,0,0))
	check(pickup.visuals_active(),"hysteresis keeps visible at 28m")
	pickup.update_presentation(origin+Vector3(14,0,0))
	check(not pickup.visuals_active() and pickup.available(),"far visuals hidden but item available")
	pickup.update_presentation(origin+Vector3(17,0,0))
	check(not pickup.visuals_active(),"hidden at 28m")
	pickup.update_presentation(origin+Vector3(20,0,0))
	check(pickup.visuals_active() and pickup.get_child(0)==visual,"reuses existing visual nodes")
	var bag:=Bag.new()
	check(not pickup.interact(bag,origin),"distance interaction unchanged")
	check(not pickup.interact(bag,pickup.global_position) and pickup.available(),"full bag retains pickup")
	bag.allowed=true
	check(pickup.interact(bag,pickup.global_position),"valid pickup succeeds")
	check(not pickup.interact(bag,pickup.global_position) and bag.items.size()==1 and bag.items[0]==piece,"no duplicate item or changed payload")
	await process_frame
	check(not is_instance_valid(pickup),"collected pickup removed")
	var near:=Pickup.new()
	near.payload=piece
	near.display_name="Pieza cercana"
	zone.add_child(near)
	check(near.visuals_active(),"default direct pickup keeps legacy visuals")
	zone.free()
	print("PICKUP_PRESENTATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
