extends RefCounted
# Expedition-local ledger. Each slot has a stable current member and cooldown.
const SLOT_COUNT:=3
const REPLACE_SECONDS:=15.0
const MAX_PER_SLOT:=3
const REGION_BUDGET:=48
var _owners:Dictionary={}
var _region_counts:Dictionary={}

static func eligible(id:String,creature:String)->bool:
	if id.begins_with("summon/"):return false
	var family:=creature.get_slice("-",1)
	return family=="cultist" or (family in ["mage","ghost"] and posmod(id.hash(),10)<3)

func due(zone:String,owner:String,delta:float,defeated:Callable)->Array[int]:
	var out:Array[int]=[]
	if not is_finite(delta) or delta<0 or int(_region_counts.get(zone,0))>=REGION_BUDGET:return out
	if not _owners.has(owner):
		_owners[owner]=[{"id":"","left":0.0,"used":0},{"id":"","left":2.0,"used":0},{"id":"","left":4.0,"used":0}]
	var slots:Array=_owners[owner]
	for i in SLOT_COUNT:
		var s:Dictionary=slots[i]
		if not str(s.id).is_empty():
			if not defeated.call(s.id):continue
			s.id=""
			s.left=REPLACE_SECONDS
			continue
		if int(s.used)>=MAX_PER_SLOT:continue
		s.left=maxf(0.0,float(s.left)-delta)
		if s.left<=0.0:out.append(i)
	return out

func next_id(zone:String,owner:String,slot:int)->String:
	if not _owners.has(owner) or slot<0 or slot>=SLOT_COUNT or int(_region_counts.get(zone,0))>=REGION_BUDGET:return ""
	var s:Dictionary=_owners[owner][slot]
	if not str(s.id).is_empty() or float(s.left)>0.0 or int(s.used)>=MAX_PER_SLOT:return ""
	return "summon/%s/%03d"%[zone,int(_region_counts.get(zone,0))+1]

func commit(zone:String,owner:String,slot:int,id:String)->bool:
	if id.is_empty() or next_id(zone,owner,slot)!=id:return false
	var s:Dictionary=_owners[owner][slot]
	s.id=id
	s.used=int(s.used)+1
	_region_counts[zone]=int(_region_counts.get(zone,0))+1
	return true
