extends "res://scripts/items/chest.gd"
const Sites=preload("res://scripts/open_world_content/catalog.gd")
signal claimed
var journey
var spec:Dictionary={}

static func plan(layout:Dictionary,members:Array,placements:Array)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	var seen:Dictionary={}
	for member in members:
		if member.get("eventKind","")!="guarded_chest":continue
		var id:String=member.eventId
		if seen.has(id):continue
		seen[id]=true
		out.append({"id":"treasure/"+id,"eventId":id,"kind":"guarded_chest","zone":layout.zoneId,"x":member.x,"y":member.y,"level":member.level})
	var ruins:Array[Dictionary]=[]
	var enclaves:Array[Dictionary]=[]
	for placement in placements:
		var site:=Sites.get_site(str(placement.get("siteId","")))
		if not site.is_empty() and site.zoneId==layout.zoneId:
			if site.kind=="ruin":ruins.append(placement)
			elif site.kind=="enclave":enclaves.append(placement)
	if not ruins.is_empty():
		var row:Dictionary=ruins[posmod(int(layout.seed),ruins.size())]
		out.append({"id":"treasure/"+str(row.siteId),"kind":"buried","zone":layout.zoneId,"x":row.x,"y":row.y,"level":mini(70,int(layout.level)+2)})
	if not enclaves.is_empty():
		var row:Dictionary=enclaves[posmod(int(layout.seed)^0xBEE,enclaves.size())]
		out.append({"id":"treasure/"+str(row.siteId),"kind":"wandering_merchant","zone":layout.zoneId,"x":row.x,"y":row.y,"level":layout.level})
	return out

func _ready()->void:
	super._ready()
	if spec.kind=="wandering_merchant":
		# Original simple merchant silhouette; no physical collider or second shop.
		for node in get_children():
			if node is MeshInstance3D:node.hide()
		var body:=MeshInstance3D.new()
		var cloak:=CylinderMesh.new()
		cloak.top_radius=.24
		cloak.bottom_radius=.42
		cloak.height=1.1
		body.mesh=cloak
		body.position.y=.55
		var cloth:=StandardMaterial3D.new()
		cloth.albedo_color=Color("#8c6942")
		body.material_override=cloth
		add_child(body)
		var head:=MeshInstance3D.new()
		var ball:=SphereMesh.new()
		ball.radius=.19
		ball.height=.38
		head.mesh=ball
		head.position.y=1.27
		add_child(head)
		caption.position.y=1.8
	refresh_caption()

func available()->bool:
	return not opened and journey!=null and journey.treasure_available(chest_id)

func refresh_caption()->void:
	if not is_instance_valid(caption):return
	if spec.kind=="wandering_merchant":
		caption.text="Mercader errante · regalo recibido" if opened else "Mercader errante · recibir regalo · E"
	elif opened:caption.text="Tesoro recuperado" if spec.kind=="buried" else "Cofre abierto"
	elif spec.kind=="buried":caption.text="Tesoro enterrado · E"
	else:caption.text="Cofre custodiado · E" if available() else "Cofre sellado · derrotá a sus guardianes"

func interact(inventory,actor_position:Vector3)->bool:
	if not available():return false
	if not super.interact(inventory,actor_position):return false
	if not journey.claim_treasure(chest_id):
		push_error("Treasure claim rejected after transfer: "+chest_id)
		return false
	refresh_caption()
	claimed.emit()
	return true
