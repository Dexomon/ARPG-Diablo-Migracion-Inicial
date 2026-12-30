extends RefCounted
## Legacy checkpoints keep their original paths. Additional profiles are isolated by opaque ID.
const Classes=preload("res://scripts/character/class_catalog.gd")
const Store=preload("res://scripts/character/profile_store.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Factory=preload("res://scripts/character/profile_factory.gd")
const Loot=preload("res://scripts/integration/loot_bridge.gd")
const Stats=preload("res://scripts/integration/equipment_stats.gd")
const Look=preload("res://scripts/character/appearance.gd")
const MAX_CHARACTERS=12
const ARCHIVED=".edran-archived"
static func valid_id(id:Variant)->bool:
	if not id is String or id.length()!=37 or not id.begins_with("hero-"): return false
	for c in id.substr(5):
		if c not in "0123456789abcdef": return false
	return true
static func directory(root:String,id:String)->String:
	if Classes.valid(id): return Classes.profile_directory(root,id)
	if valid_id(id): return root.path_join("roster").path_join(id)
	return ""
static func archived(path:String)->bool:
	return not path.is_empty() and FileAccess.file_exists(path.path_join(ARCHIVED))
static func inspect(root:String,saving:bool,core_enabled:bool)->Dictionary:
	var result:Dictionary={}
	if not saving or not core_enabled: return result
	var loot=Loot.new()
	var stats=Stats.new()
	if not loot.enable() or not stats.enable(loot):return result
	var ids:Array=Classes.IDS.duplicate()
	var dir=DirAccess.open(root.path_join("roster"))
	if dir!=null:
		var names=Array(dir.get_directories())
		names.sort()
		for id in names:
			if valid_id(id):ids.append(id)
	for id in ids:
		var path=directory(root,id)
		if archived(path):continue
		var store=Store.new()
		store.directory=path
		if not store.has_files():continue
		var cls:String=id if Classes.valid(id) else ""
		var row:Dictionary={"id":id,"classId":cls,"status":"blocked","name":Classes.definition(cls).get("name","Perfil bloqueado"),"level":0,"paragon":0,"difficulty":0,"modified":0}
		for e in store.candidates():
			if cls.is_empty() and Classes.valid(e.profile.get("cls")):cls=e.profile.cls
			if not Classes.valid(cls):continue
			var actual_id:String=id if valid_id(id) else ""
			var r=Profile.reconstruct(e.profile,loot,stats,"roster-inspection",cls,actual_id)
			if r.is_empty():continue
			var progress:Dictionary=r.progression.snapshot()
			row={"id":id,"classId":cls,"status":"saved","appearance":r.appearance,"lookRevision":_stamp(e) if e.profile.schema==Profile.SCHEMA else "","worn":r.inventory.equipment().keys(),"name":r.displayName if not r.displayName.is_empty() else Classes.definition(cls).name,"level":progress.level,"paragon":progress.paragonRank,"difficulty":r.difficulty,"modified":FileAccess.get_modified_time(path.path_join("profile_%d.json"%e.slot))}
			break
		# Unknown class in a corrupt opaque profile still occupies a slot.
		if not Classes.valid(row.classId): row.classId=Classes.DEFAULT
		result[id]=row
	return result
static func create(root:String,cls:String,name:String,difficulty:int,appearance:Dictionary={})->String:
	if root.is_empty() or not Classes.valid(cls):return ""
	var roster=inspect(root,true,true)
	if roster.size()>=MAX_CHARACTERS or roster.values().any(func(r):return r.name.to_lower()==name.to_lower()):return ""
	var old=directory(root,cls)
	var store=Store.new()
	store.directory=old
	if not store.has_files() and not archived(old):
		return cls if Factory.create(root,cls,name,difficulty,"","",appearance) else ""
	var id="hero-"+Crypto.new().generate_random_bytes(16).hex_encode()
	var path=directory(root,id)
	if DirAccess.dir_exists_absolute(path):return ""
	return id if Factory.create(root,cls,name,difficulty,id,path,appearance) else ""
## Archive by durable marker, not by deleting or overwriting either journal slot.
## Old files remain byte-identical and can be recovered offline by removing marker.
static func archive(root:String,id:String,name:String)->bool:
	var roster=inspect(root,true,true)
	var row:Dictionary=roster.get(id,{})
	if row.get("status")!="saved" or row.get("name")!=name:return false
	var path=directory(root,id)
	if path.is_empty() or archived(path):return false
	var tmp=path.path_join(ARCHIVED+".tmp-"+Crypto.new().generate_random_bytes(8).hex_encode())
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify({"id":id,"name":name,"archived":true}))
	f.flush()
	f.close()
	if DirAccess.rename_absolute(tmp,path.path_join(ARCHIVED))!=OK:
		DirAccess.remove_absolute(tmp)
		return false
	return archived(path)

# Bind an edit to the exact checkpoint inspected by the title controller.
static func _stamp(entry:Dictionary)->String:
	return JSON.stringify(entry,"",true,true).sha256_text()

static func edit_appearance(root:String,id:String,expected:Dictionary,draft:Dictionary)->bool:
	if root.is_empty() or expected.get("id")!=id or expected.get("status")!="saved": return false
	var path:=directory(root,id)
	if path.is_empty() or archived(path): return false
	var cls:String=expected.classId
	var look:=Look.normalized(cls,draft)
	if look.is_empty() or Look.lineage(look)!=Look.lineage(expected.appearance): return false
	var store:=Store.new()
	store.directory=path
	var loot:=Loot.new()
	var stats:=Stats.new()
	if not loot.enable() or not stats.enable(loot): return false
	var uid:=id if valid_id(id) else ""
	for entry in store.candidates():
		if Profile.reconstruct(entry.profile,loot,stats,"appearance-check",cls,uid).is_empty(): continue
		if entry.profile.schema!=Profile.SCHEMA or _stamp(entry)!=expected.get("lookRevision"): return false
		if look==entry.profile.get("appearance",{}): return true
		var next:Dictionary=entry.profile.duplicate(true)
		next.appearance=look
		if Profile.reconstruct(next,loot,stats,"appearance-write",cls,uid).is_empty(): return false
		return store.save(next,entry.slot)
	return false
