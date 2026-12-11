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
	for placement in placements:
		var site:=Sites.get_site(str(placement.get("siteId","")))
		if not site.is_empty() and site.zoneId==layout.zoneId and site.kind=="ruin":ruins.append(placement)
	if not ruins.is_empty():
		var row:Dictionary=ruins[posmod(int(layout.seed),ruins.size())]
		out.append({"id":"treasure/"+str(row.siteId),"kind":"buried","zone":layout.zoneId,"x":row.x,"y":row.y,"level":mini(70,int(layout.level)+2)})
	return out

func _ready()->void:
	super._ready()
	refresh_caption()

func available()->bool:
	return not opened and journey!=null and journey.treasure_available(chest_id)

func refresh_caption()->void:
	if not is_instance_valid(caption):return
	if opened:caption.text="Tesoro recuperado" if spec.kind=="buried" else "Cofre abierto"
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
