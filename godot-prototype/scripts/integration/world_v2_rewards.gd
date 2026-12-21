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
const RiftRun=preload("res://scripts/activities/rift_run.gd")
const ActivityCatalog=preload("res://scripts/activities/activity_catalog.gd")
const ContractBoard=preload("res://scripts/activities/contract_board.gd")
var appearance: Dictionary = {}
var _contract_boards:Dictionary={}
const CONTRACT_XP_FRACTION:=.6
const MAX_EVENTS:=4096
const MAX_PENDING:=128
const RETRY_BATCH:=8
var loot:=Loot.new()
var stats:=Equipment.new()
var inventory:=Inventory.new()
var workshop:=Workshop.new()
var paragon:Paragon
var skills
var passive
var _issuer:Issuer
var _progress
var _battle
var _id:=""
var _difficulty:=0
var _seed:=0
var _receipts:Dictionary={}
var _pending:Dictionary={}
var _busy:=false
var _queue:Array[String]=[]
var _pending_limit:=MAX_PENDING

func _init(pending_limit:int=MAX_PENDING)->void:
	_pending_limit=clampi(pending_limit,1,MAX_PENDING)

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

func restore_character(profile:Dictionary,battle,seed:int,difficulty:int)->bool:
	# Fresh expedition only. Existing ownership is preserved, not the old
	# run's identity. The verified session loader uses the private path below.
	return _restore_character_identity(profile,battle,seed,difficulty,"v2-pilot/"+Crypto.new().generate_random_bytes(8).hex_encode())

func _restore_character_identity(profile:Dictionary,battle,seed:int,difficulty:int,next_id:String)->bool:
	if not _id.is_empty() or not battle.ready() or seed<0 or seed>4294967295 or difficulty not in range(4):return false
	var suffix:=next_id.trim_prefix("v2-pilot/")
	if not next_id.begins_with("v2-pilot/") or suffix.length()!=16 or not suffix.is_valid_hex_number(false):return false
	if profile.get("schema")!=Profile.SCHEMA or profile.has("characterId") or profile.get("difficulty")!=difficulty:return false
	if not loot.enable() or not stats.enable(loot):return false
	var restored:=Profile.reconstruct(profile,loot,stats,next_id,str(profile.get("cls","")))
	if restored.is_empty() or restored.difficulty!=difficulty:return false
	if not _valid_gem_claims(restored.workshop.snapshot()):return false
	_progress=restored.progression
	appearance=restored.appearance
	_battle=battle
	_seed=seed
	_difficulty=difficulty
	_id=next_id
	inventory=restored.inventory
	workshop=restored.workshop
	paragon=restored.paragon
	skills=restored.skills
	passive=restored.passive
	_issuer=Issuer.new(loot,_id,seed)
	return not preview().is_empty()

func checkpoint_context()->Dictionary:
	return {"seed":_seed,"difficulty":_difficulty,"level":inventory.level,"classId":inventory.character_class} if workshop.ready() else {}

func progression_authority():return _progress

func preview()->Dictionary:
	return workshop.preview(inventory.character_class,_progress.snapshot(),{},paragon.snapshot()) if workshop.ready() else {}

func _context(id:String,source:String,level:int,difficulty:int,player_level:int)->Dictionary:
	return {"encounterId":_id,"rewardId":id,"source":source,"encounterLevel":level,"difficultyIndex":difficulty,"cls":inventory.character_class,"playerLevel":player_level,"unlockedTorment":0,"highestRift":0}

func _claim_key(id:String)->String:
	# Canonical Loot valid_key allows at most 128 UTF-16 units. A full
	# region/expedition ID plus the session prefix may exceed it.
	return "v2/"+(_id+"/"+id).sha256_text()

func _completed(row:Dictionary)->bool:
	return row.income and row.loot and row.progress and (row.kind!="contract" or row.claimed)

func record(event:Dictionary,profile:Dictionary,difficulty:int)->bool:
	if _busy or not workshop.ready() or difficulty not in range(4) or not Rules.shape(event,["id","archetype","activityId","level","elite"]):return false
	if not Rules.ascii_id(event.id,128) or not Rules.integer(event.level,1,70) or not Rules.member(event.archetype,Rules.ARCHETYPES) or not Rules.member(event.activityId,Rules.LOCATIONS) or not event.elite is bool or event.elite!=(event.archetype=="élite"):return false
	if event.level!=profile.get("level") or event.archetype!=profile.get("archetype"):return false
	var id:String=event.id
	var source:=DungeonBridge.loot_source(event.archetype)
	if source.is_empty() or _battle.encounter(int(event.level),difficulty,event.archetype)!=profile:return false
	if not _receipts.has(id):
		if _receipts.size()>=MAX_EVENTS:return false
		_receipts[id]={"kind":"enemy","event":event.duplicate(true),"profile":profile.duplicate(true),"encounterLevel":int(event.level),"difficulty":difficulty,"source":source,"level":0,"xp":0.0,"income":false,"loot":false,"progress":false}
		_queue.append(id)
	var row:Dictionary=_receipts[id]
	if row.kind!="enemy" or row.event!=event or row.profile!=profile or row.difficulty!=difficulty:return false
	if _completed(row):return true
	retry_pending()
	return _completed(_receipts[id])

func record_rift(run:RiftRun)->bool:
	# The actual terminal run is supplied by the scene, never by a panel.
	if _busy or not workshop.ready() or not is_instance_valid(run):return false
	var state:=run.snapshot()
	var result:=run.result()
	if state.get("state")!="won" or result.is_empty() or state.get("result")!=result or result.get("won")!=true or result.get("reason")!="guardian":return false
	var c:Dictionary=result.get("context",{})
	var quote:=ActivityCatalog.entry_quote(c)
	if quote.is_empty() or c.activityType not in ["rift","extreme_rift"] or c.cls!=inventory.character_class or c.difficultyIndex not in range(4) or c.level>inventory.level:return false
	if result.get("activityType")!=c.activityType or result.get("runId")!=c.runId or result.get("receiptId")!="activity-result/"+c.runId or result.get("tier")!=c.tier:return false
	if c.activityType=="extreme_rift" and not result.get("inTime",false):return false
	var source:String=ActivityCatalog.get_type(c.activityType).source
	if result.get("source")!=source:return false
	var id:String=result.receiptId
	if not _receipts.has(id):
		if _receipts.size()>=MAX_EVENTS:return false
		_receipts[id]={"kind":"rift","event":result.duplicate(true),"profile":{},"encounterLevel":int(c.level),"difficulty":int(c.difficultyIndex),"source":source,"level":0,"xp":0.0,"income":false,"loot":false,"progress":false}
		_queue.append(id)
	var row:Dictionary=_receipts[id]
	if row.kind!="rift" or row.event!=result:return false
	if _completed(row):return true
	retry_pending()
	return _completed(_receipts[id])

func record_contract(board:ContractBoard,contract_id:String,difficulty:int)->bool:
	if _busy or not workshop.ready() or not is_instance_valid(board) or difficulty not in range(4):return false
	var id:="contract-result/"+contract_id
	var quote:=board.quote_claim(contract_id)
	if quote.is_empty():
		return _contract_boards.get(id)==board and _receipts.has(id) and _completed(_receipts[id]) and contract_id in board.snapshot().get("claimed",[])
	if quote.receiptId!=id or quote.source!="contrato" or quote.rewardKind not in ["gold","materials","item","xp"] or quote.level>inventory.level:return false
	if not _receipts.has(id):
		if _receipts.size()>=MAX_EVENTS:return false
		# Gold and materials use the same existing canonical income package.
		# Item-only claims use Loot2, XP-only claims use the legacy 60% rule
		# applied to the current canonical progression threshold.
		_receipts[id]={"kind":"contract","event":quote.duplicate(true),"profile":{},"encounterLevel":int(quote.level),"difficulty":difficulty,"source":"contrato","level":0,"xp":0.0,"income":quote.rewardKind not in ["gold","materials"],"loot":quote.rewardKind!="item","progress":quote.rewardKind!="xp","claimed":false}
		_contract_boards[id]=board
		_queue.append(id)
	var row:Dictionary=_receipts[id]
	if row.kind!="contract" or row.event!=quote or row.difficulty!=difficulty or _contract_boards.get(id)!=board:return false
	if _completed(row):return true
	retry_pending()
	return _completed(_receipts[id])

func activity_receipt(id:String)->Dictionary:
	var row:Dictionary=_receipts.get(id,{})
	if row.get("kind") not in ["rift","contract"]:return {}
	return {"id":id,"kind":row.kind,"source":row.source,"rewardKind":row.event.get("rewardKind","bundle"),"income":row.income,"loot":row.loot,"complete":_completed(row),"pendingItem":_pending.has(id)}

# Only V2 reserves these receipt pairs. Legacy workshop identifiers are free-form.
static func _valid_gem_claims(state: Dictionary) -> bool:
	var receipts := {}
	for token in state.shop.receipts:
		if token.begins_with(Workshop.RIFT_XP_PREFIX + "v2/"):
			receipts[token.trim_prefix(Workshop.RIFT_XP_PREFIX)] = true
	var claims := {}
	for claim in state.economy.claims:
		claims[claim] = true
	for claim in state.shop.rifts:
		if not claims.has(claim) or not receipts.erase(claim):
			return false
	return receipts.is_empty() and not Workshop.RiftAwards.pending(state.shop, state.economy).is_empty()

# The caller selects a receipt and a gem, never a tier, clock or XP amount.
# The stored event was validated by record_rift against the terminal RiftRun.
func claim_rift_gem_xp(receipt_id: String, gem_id: String) -> bool:
	if _busy or not workshop.ready() or _pending.has(receipt_id):
		return false
	var row: Dictionary = _receipts.get(receipt_id, {})
	if row.get("kind") != "rift" or not _completed(row):
		return false
	var result: Dictionary = row.event
	if result.activityType != "extreme_rift" or not result.inTime:
		return false
	return commit_rift_gem(quote_rift_gem(_claim_key(receipt_id), gem_id))

# An awarded piece still in transit blocks spending and checkpoint export.
# A restored award belongs to a previous expedition, with a distinct claim.
func pending_rift_gems() -> Dictionary:
	if _busy or not workshop.ready():
		return {}
	var tiers := workshop._earned_rifts()
	for id in _pending:
		tiers.erase(_claim_key(id))
	for id in _queue:
		tiers.erase(_claim_key(id))
	return tiers

func quote_rift_gem(claim: String, gem_id: String) -> Dictionary:
	if not pending_rift_gems().has(claim):
		return {}
	return workshop._rift_gem_candidate(claim, gem_id).get("quote", {})

func commit_rift_gem(quote: Dictionary) -> bool:
	if not pending_rift_gems().has(quote.get("claim")):
		return false
	_busy = true
	var applied := workshop._credit_rift_gem(quote)
	_busy = false
	return applied

func _settle(id:String)->bool:
	var row:Dictionary=_receipts[id]
	# FIFO: a blocked item cannot make a later receipt advance the level
	# before the earlier income/loot/XP legs have been settled.
	if not row.loot and _pending.size()>=_pending_limit:return false
	if row.kind=="contract":
		var board:ContractBoard=_contract_boards.get(id)
		if not is_instance_valid(board) or board.quote_claim(row.event.contractId)!=row.event:return false
	_busy=true
	if row.level==0:
		var level:int=_progress.snapshot().level
		var xp:float=_battle.xp(row.profile,level) if row.kind=="enemy" else (float(_progress.snapshot().required)*CONTRACT_XP_FRACTION if row.kind=="contract" and row.event.rewardKind=="xp" else 0.0)
		if not is_finite(xp) or xp<0:
			_busy=false
			return false
		row.level=level
		row.xp=xp
	var claim:=_claim_key(id)
	if not row.income:
		if inventory.level!=row.level:
			_busy=false
			return false
		var tier: int = row.event.tier if row.kind == "rift" else 0
		var gain:=workshop.credit_encounter(_context(id,row.source,row.encounterLevel,row.difficulty,row.level),claim,_seed,tier)
		row.income=not gain.is_empty()
	if row.income and not row.loot:
		var item:=_issuer.issue_enemy(id,row.source,row.encounterLevel,inventory.character_class,row.level,row.difficulty) if row.kind=="enemy" else _issuer.issue(id,row.source,row.encounterLevel,inventory.character_class,row.level,row.difficulty)
		row.loot=_issuer.has_receipt(id)
		if not item.is_empty():_pending[id]=item
	if row.income and row.loot and not row.progress:
		row.progress=row.xp==0.0 or not _progress.grant(claim,row.xp).is_empty()
		inventory.level=_progress.snapshot().level
	if row.kind=="contract" and row.income and row.loot and row.progress and not row.claimed:
		row.claimed=_contract_boards[id].mark_claimed(row.event.contractId,id)
	_receipts[id]=row
	_busy=false
	return _completed(row)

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

func retry_pending()->int:
	if _busy:return 0
	collect_pending()
	var settled:=0
	while not _queue.is_empty() and settled<RETRY_BATCH:
		var id:String=_queue.front()
		if not _settle(id):break
		_queue.pop_front()
		settled+=1
		collect_pending()
	return settled

# The same run identity that enabled this workshop. It is recreated on load,
# never serialized as a campaign ID or reused to resume an old quote.
func workshop_owner() -> String:
	return _id if workshop.ready() else ""

func compare_offer(offer_id: String, revision: int) -> Dictionary:
	if _busy or not workshop.ready():
		return {"available":false,"reason":"El taller está ocupado."}
	var piece := workshop.merchant_piece(offer_id,revision)
	if piece.is_empty():
		return {"available":false,"reason":"Actualizá la oferta."}
	var candidate := workshop.preview_merchant(offer_id,revision,inventory.character_class,
		_progress.snapshot(),paragon.snapshot())
	var result := _comparison(preview(),candidate)
	var equipped: Dictionary = inventory.equipment().get(piece.slot,{})
	result.current = "Ranura vacía" if equipped.is_empty() else inventory.label_for(equipped)
	return result

func compare(id:String)->Dictionary:
	return _comparison(preview(), _replacement(id))

func _replacement(id:String)->Dictionary:
	return workshop.preview_replacement(id,inventory.character_class,_progress.snapshot(),{},paragon.snapshot())

# The detailed view must use the same two evaluations for the deltas and
# their sources, including loss of set thresholds or changes to resonance.
func replacement_view(id: String) -> Dictionary:
	if _busy or not workshop.ready():
		return {}
	for item in inventory.bag():
		if item.id != id:
			continue
		var old := preview()
		var next := _replacement(id)
		var equipped: Dictionary = inventory.equipment().get(item.slot, {})
		return {
			"characterId":_id, "cls":inventory.character_class, "candidateId":id,
			"slot":item.slot, "targetSlot":item.slot,
			"twoHand":item.get("twoHand",false), "twoHandVerified":false,
			"current":"Ranura vacía" if equipped.is_empty() else inventory.label_for(equipped),
			"comparison":_comparison(old, next),
			"before":old.get("contributions",[]), "after":next.get("contributions",[]),
			"priorSets":old.get("resonance",{}).get("gear",{}).get("sets",[]),
			"nextSets":next.get("resonance",{}).get("gear",{}).get("sets",[]),
			"priorBudget":old.get("resonance",{}).get("spent"),
			"nextBudget":next.get("resonance",{}).get("spent")
		}
	return {}

func _comparison(old:Dictionary,next:Dictionary)->Dictionary:
	if old.is_empty() or next.is_empty():return {"available":false,"reason":"Revisá clase, nivel y compatibilidad de gemas."}
	var a:Dictionary=_battle.attack_profile(old.effective)
	var b:Dictionary=_battle.attack_profile(next.effective)
	if a.is_empty() or b.is_empty():return {"available":false,"reason":"Perfil de ataque no disponible."}
	return {"available":true,"metrics":[{"name":"DPS básico","old":a.dps,"new":b.dps},{"name":"Vida máxima","old":old.effective.health,"new":next.effective.health},{"name":"Resistencia","old":old.effective.resistance,"new":next.effective.resistance},{"name":"Armadura","old":old.effective.armor,"new":next.effective.armor}]}

func capture_verified()->Dictionary:
	# In-memory checkpoint only. Do not export with unresolved drops/receipts.
	if _busy or not _pending.is_empty():return {}
	for row in _receipts.values():
		if not _completed(row):return {}
	var state:=Profile.capture(_progress,inventory,workshop,_difficulty,paragon,passive,skills,null,"","",[],appearance)
	if state.is_empty():return {}
	var restored:=Profile.reconstruct(state,loot,stats,_id+"/verify",inventory.character_class)
	if restored.is_empty() or restored.inventory.export_state()!=inventory.export_state() or restored.progression.export_state()!=_progress.export_state() or restored.workshop.snapshot()!=workshop.snapshot():return {}
	return state

func inspection()->Dictionary:
	var completed:=_receipts.size()-_queue.size()
	# Each new receipt enters FIFO once and leaves only after all legs settle.
	# Only the FIFO head can finish before its pop during reentrant signals.
	if not _queue.is_empty() and _completed(_receipts[_queue.front()]):
		completed+=1
	return {"events":_receipts.size(),"completed":completed,"pending":_pending.size(),"queued":_queue.size(),"pendingLimit":_pending_limit,"queueLimit":MAX_EVENTS,"pieces":_issuer.piece_count() if _issuer!=null else 0,"gold":workshop.wallet_gold(),"bag":inventory.bag_count(),"level":inventory.level}
