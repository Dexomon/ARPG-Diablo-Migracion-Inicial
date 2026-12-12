extends RefCounted
## Disposable economy: same canonical loot, income, equipment and progression
## authorities as Arena. No writes to ProfileStore. A staged receipt never
## replays a successful leg; uncollected items remain in the temporary ledger.
const Loot=preload("res://scripts/integration/loot_bridge.gd")
const Equipment=preload("res://scripts/integration/equipment_stats.gd")
const Inventory=preload("res://scripts/items/inventory.gd")
const Workshop=preload("res://scripts/workshop/workshop_authority.gd")
const Issuer=preload("res://scripts/integration/reward_issuer.gd")
const Paragon=preload("res://scripts/progression/paragon_allocation.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Rules=preload("res://scripts/activities/activity_rules.gd")
const DungeonBridge=preload("res://scripts/integration/dungeon_scene_bridge.gd")
const MAX_EVENTS:=4096
const MAX_PENDING:=128
var loot:=Loot.new()
var stats:=Equipment.new()
var inventory:=Inventory.new()
var workshop:=Workshop.new()
var paragon:Paragon
var skills
var _issuer:Issuer
var _progress
var _battle
var _id:=""
var _difficulty:=0
var _seed:=0
var _receipts:Dictionary={}
var _pending:Dictionary={}
var _busy:=false

func configure(progress,battle,cls:String,seed:int,difficulty:int)->bool:
	if not _id.is_empty() or not battle.ready() or seed<0 or seed>4294967295 or difficulty not in range(4):return false
	if not loot.enable() or not stats.enable(loot) or not inventory.configure_loot2(loot):return false
	_progress=progress
	_battle=battle
	_seed=seed
	_difficulty=difficulty
	_id="v2-pilot/"+Crypto.new().generate_random_bytes(8).hex_encode()
	inventory.character_class=cls
	inventory.level=progress.snapshot().level
	paragon=Paragon.new(progress)
	if not workshop.enable(inventory,stats,_id):return false
	workshop.difficulty=difficulty
	_issuer=Issuer.new(loot,_id,seed)
	return not preview().is_empty()

func preview()->Dictionary:
	return workshop.preview(inventory.character_class,_progress.snapshot(),{},paragon.snapshot()) if workshop.ready() else {}

func _context(id:String,source:String,level:int,difficulty:int,player_level:int)->Dictionary:
	return {"encounterId":_id,"rewardId":id,"source":source,"encounterLevel":level,"difficultyIndex":difficulty,"cls":inventory.character_class,"playerLevel":player_level,"unlockedTorment":0,"highestRift":0}

func record(event:Dictionary,profile:Dictionary,difficulty:int)->bool:
	if _busy or not workshop.ready() or difficulty not in range(4) or not Rules.ascii_id(event.get("id"),128) or event.get("level")!=profile.get("level") or event.get("archetype")!=profile.get("archetype"):return false
	var id:String=event.id
	var source:=DungeonBridge.loot_source(event.archetype)
	if source.is_empty() or _battle.encounter(int(event.level),difficulty,event.archetype)!=profile:return false
	if not _receipts.has(id):
		if _receipts.size()>=MAX_EVENTS:return false
		var level:int=_progress.snapshot().level
		var xp:float=_battle.xp(profile,level)
		if not is_finite(xp) or xp<0:return false
		_receipts[id]={"event":event.duplicate(true),"profile":profile.duplicate(true),"difficulty":difficulty,"source":source,"level":level,"xp":xp,"income":false,"loot":false,"progress":false}
	var row:Dictionary=_receipts[id]
	if row.event!=event or row.profile!=profile or row.difficulty!=difficulty:return false
	return _settle(id)

func _settle(id:String)->bool:
	var row:Dictionary=_receipts[id]
	_busy=true
	# Income uses current canonical inventory level; do it before the XP leg.
	if not row.income:
		if inventory.level!=row.level:
			_busy=false
			return false
		var gain:=workshop.credit_encounter(_context(id,row.source,int(row.event.level),row.difficulty,row.level),_id+"/"+id)
		row.income=not gain.is_empty()
	if row.income and not row.loot and _pending.size()<MAX_PENDING:
		var item:=_issuer.issue_enemy(id,row.source,int(row.event.level),inventory.character_class,row.level,row.difficulty)
		row.loot=_issuer.has_receipt(id)
		if not item.is_empty():_pending[id]=item
	if row.income and row.loot and not row.progress:
		# A canonical zero-XP encounter still earns its independent income/loot.
		row.progress=row.xp==0.0 or not _progress.grant(_id+"/"+id,row.xp).is_empty()
		inventory.level=_progress.snapshot().level
	_receipts[id]=row
	_busy=false
	collect_pending()
	return row.income and row.loot and row.progress

func collect_pending()->int:
	if _busy:return 0
	_busy=true
	var collected:=0
	for id in _pending.keys():
		if inventory.bag_count()>=inventory.capacity:break
		var item:Dictionary=_pending[id]
		if inventory.add(item):
			_pending.erase(id)
			collected+=1
	_busy=false
	return collected

func retry_pending()->void:
	collect_pending()
	for id in _receipts:
		var row:Dictionary=_receipts[id]
		if not (row.income and row.loot and row.progress):
			if not _settle(id):break

func compare(id:String)->Dictionary:
	var old:=preview()
	var next:=workshop.preview_replacement(id,inventory.character_class,_progress.snapshot(),{},paragon.snapshot())
	if old.is_empty() or next.is_empty():return {"available":false,"reason":"No equipable"}
	var a:Dictionary=_battle.attack_profile(old.effective)
	var b:Dictionary=_battle.attack_profile(next.effective)
	if a.is_empty() or b.is_empty():return {"available":false}
	return {"available":true,"metrics":[{"name":"DPS básico","old":a.dps,"new":b.dps},{"name":"Vida máxima","old":old.effective.health,"new":next.effective.health},{"name":"Resistencia","old":old.effective.resistance,"new":next.effective.resistance},{"name":"Armadura","old":old.effective.armor,"new":next.effective.armor}]}

func capture_verified()->Dictionary:
	# In-memory checkpoint only. Do not export with unresolved drops/receipts.
	if _busy or not _pending.is_empty():return {}
	for row in _receipts.values():
		if not (row.income and row.loot and row.progress):return {}
	var state:=Profile.capture(_progress,inventory,workshop,_difficulty,paragon,null,skills)
	if state.is_empty():return {}
	var restored:=Profile.reconstruct(state,loot,stats,_id+"/verify",inventory.character_class)
	if restored.is_empty() or restored.inventory.export_state()!=inventory.export_state() or restored.progression.export_state()!=_progress.export_state() or restored.workshop.snapshot()!=workshop.snapshot():return {}
	return state

func inspection()->Dictionary:
	var completed:=0
	for row in _receipts.values():
		if row.income and row.loot and row.progress:completed+=1
	return {"events":_receipts.size(),"completed":completed,"pending":_pending.size(),"pieces":_issuer.piece_count() if _issuer!=null else 0,"gold":workshop.wallet_gold(),"bag":inventory.bag_count(),"level":inventory.level}
