extends RefCounted
## One atomic expedition envelope. No nodes are installed or rewards issued
## during preparation. This is independent of the older character journal.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const Store=preload("res://scripts/character/profile_store.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const JourneyCodec=preload("res://scripts/integration/world_v2_journey_codec.gd")
const RewardsCodec=preload("res://scripts/integration/world_v2_reward_checkpoint.gd")
const Fog=preload("res://scripts/integration/world_v2_exploration_checkpoint.gd")
const Events=preload("res://scripts/integration/world_v2_event_checkpoint.gd")
const Activities=preload("res://scripts/integration/world_v2_activity_checkpoint.gd")
const Journal=preload("res://scripts/integration/world_v2_endgame_checkpoint.gd")
const Adapter=preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Player=preload("res://scripts/player.gd")
const FORMAT:="edran-v2-complete-expedition-1"
const DIRECTORY:="user://edran-world-v2-expedition"
const TEST_PREFIX:="user://edran-v2-expedition-test-"
const SECTIONS:=["journey","rewards","exploration","events","activities","journal","player"]
var _store:=Store.new()
var _valid_directory:=false

func _init(directory:String=DIRECTORY)->void:
	_valid_directory=directory==DIRECTORY
	if directory.begins_with(TEST_PREFIX):
		var suffix:=directory.trim_prefix(TEST_PREFIX)
		_valid_directory=suffix.length()==16 and suffix.is_valid_hex_number(false)
	if _valid_directory:_store.directory=directory

# Transient combat actions are not serialized. Only a settled player in a
# safe refuge may checkpoint; cooldowns cannot be bypassed by reloading.
static func player_settled(p:Player)->bool:
	if not is_instance_valid(p) or not p.active or not p.health.alive() or p.inventory_open or p.health.invulnerable or p.attack_timer>0 or p.skill_timer>0 or p.dodge_timer>0 or p.cooldown>0:return false
	if not p.effects._effects.is_empty() or not p.abilities._cooldowns.is_empty() or p.abilities._casting:return false
	if is_instance_valid(p.basic_flights):
		for slot in p.basic_flights._slots:
			if slot.active:return false
	var rt=p.skill_runtime
	if rt!=null:
		for field in ["_cooldowns","_charge_recharge","_flights","_jobs","_zones","_allies","_dots","_orbitals","_boomerangs","_marks","_infections","_beacons","_ultimate","_channel"]:
			if not rt.get(field).is_empty():return false
		if rt.shield>0 or rt.shield_time>0 or rt.inv_time>0 or rt.buff_time>0:return false
	return true

static func capture(scene)->Dictionary:
	if not is_instance_valid(scene) or not scene._hub_contracts_available() or not scene._return_region.is_empty() or is_instance_valid(scene._dungeon):return {}
	var p:=scene._actor as Player
	if not player_settled(p) or not is_instance_valid(scene._rewards) or not is_instance_valid(scene._events) or not is_instance_valid(scene._endgame) or not is_instance_valid(scene._map):return {}
	var journey:Journey=scene._journey
	var travel:=journey.capture_checkpoint(scene._view,p,scene._population,scene._battle)
	var decoded:=JourneyCodec.decode(travel,scene._battle)
	if decoded.is_empty():return {}
	var rewards:=RewardsCodec.capture(scene._rewards,scene._contracts)
	var exploration:=Fog.capture(journey,decoded.visits,scene._explored_regions,scene._map.explored())
	var event_data:Dictionary=scene._events.checkpoint_records()
	if event_data.is_empty():return {}
	var events:=Events.capture(journey,decoded.visits,event_data.records,event_data.elapsedMs)
	var activities:=Activities.capture(journey,decoded.visits,scene._rewards,scene._dungeon_results,scene._rift_results,scene._rift_serial,scene._rift_initial_stones,scene._rift_stones,scene._last_rift_result)
	var journal:=Journal.capture(scene._endgame,scene._rewards,scene._contracts)
	var pos:=p.global_position
	var heading:=p.heading
	var player:Dictionary={"hp":p.health.current,"maxHp":p.health.maximum,"position":[pos.x,pos.y,pos.z],"heading":[heading.x,heading.y,heading.z],
		"stamina":p.stamina,"exhausted":p.sprint_exhausted,"recovery":p.sprint_recovery_left,
		"potion":p.potion_cooldown,"resource":p.abilities.resource,"attackMode":p.attack_mode}
	var payload:Dictionary={"schema":FORMAT,"journey":travel,"rewards":rewards,"exploration":exploration,
		"events":events,"activities":activities,"journal":journal,"player":player}
	return payload if not prepare(payload,scene._battle).is_empty() else {}

static func prepare(payload:Dictionary,battle)->Dictionary:
	if not Rules.shape(payload,SECTIONS+["schema"]) or payload.schema!=FORMAT:return {}
	for key in SECTIONS:
		if not payload[key] is Dictionary or payload[key].is_empty():return {}
	var decoded:=JourneyCodec.decode(payload.journey,battle)
	if decoded.is_empty() or decoded.combatDifficulty>3 or decoded.combatDifficulty!=decoded.difficulty or World.get_hub(decoded.current).is_empty():return {}
	var journey:=Journey.new()
	if not journey.restore_checkpoint(payload.journey,battle):return {}
	var reward_data:=RewardsCodec.prepare(payload.rewards,battle)
	if reward_data.is_empty():return {}
	var rewards=reward_data.rewards
	var board=reward_data.board
	var ctx:Dictionary=rewards.checkpoint_context()
	if ctx.seed!=decoded.seed or ctx.difficulty!=decoded.difficulty or ctx.level!=decoded.level:return {}
	if not _regional_receipts(journey,decoded.visits,rewards):return {}
	var exploration:=Fog.prepare(payload.exploration,journey,decoded.visits)
	var events:=Events.prepare(payload.events,journey,decoded.visits)
	var activities:=Activities.prepare(payload.activities,journey,decoded.visits,rewards)
	var journal:=Journal.prepare(payload.journal,rewards,board)
	var player:=_player(payload.player,journey.layout_for(decoded.current),rewards.preview())
	if exploration.is_empty() or events.is_empty() or activities.is_empty() or journal.is_empty() or player.is_empty():return {}
	return {"payload":payload.duplicate(true),"journey":journey,"rewards":rewards,"board":board,"hubId":decoded.current,"seed":decoded.seed,
		"difficulty":decoded.difficulty,"exploration":exploration,"events":events,"activities":activities,"journal":journal.ledger,"player":player}

static func _regional_receipts(journey:Journey,visits:Dictionary,rewards)->bool:
	var matched:Dictionary={}
	for zone in visits:
		if not World.get_hub(zone).is_empty():continue
		if visits[zone].defeated.is_empty():continue
		var projection:=Adapter.project(journey.layout_for(zone),"")
		if not projection.get("ok",false):return false
		var members:Dictionary={}
		for member in projection.members:members[member.id]=member
		for id in visits[zone].defeated:
			var row:Dictionary=rewards._receipts.get("region/"+id,{})
			var member:Dictionary=members.get(id,{})
			if member.is_empty() or row.get("kind")!="enemy" or not rewards._completed(row) or row.event.activityId!="region" or row.event.archetype!=member.archetype or row.event.level!=member.level or row.difficulty!=journey.combat_difficulty():return false
			matched["region/"+id]=true
	for id in rewards._receipts:
		var row:Dictionary=rewards._receipts[id]
		if row.kind!="enemy":continue
		if row.event.activityId=="region":
			if not matched.has(id):return false
		elif not id.begins_with("pilot-dungeon/") and not id.begins_with("pilot-rift/"):return false
	return true

static func _number(value:Variant,low:float,high:float)->bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and value>=low and value<=high

static func _vector(raw:Variant,bound:float)->Variant:
	if not raw is Array or raw.size()!=3:return null
	for n in raw:
		if not _number(n,-bound,bound):return null
	return Vector3(raw[0],raw[1],raw[2])

static func _player(raw:Dictionary,layout:Dictionary,stats:Dictionary)->Dictionary:
	if not Rules.shape(raw,["hp","maxHp","position","heading","stamina","exhausted","recovery","potion","resource","attackMode"]) or layout.is_empty() or stats.is_empty():return {}
	var max_hp:=roundi(float(stats.effective.health))
	if not Rules.integer(raw.hp,1,max_hp,true) or not Rules.integer(raw.maxHp,max_hp,max_hp,true) or not raw.exhausted is bool or not Rules.integer(raw.attackMode,0,2,true):return {}
	if not _number(raw.stamina,0,Player.STAMINA_MAX) or not _number(raw.recovery,0,Player.SPRINT_RECOVERY_SECONDS) or not _number(raw.potion,0,Player.POTION_RECHARGE_SECONDS) or not _number(raw.resource,0,100):return {}
	if not raw.exhausted and raw.recovery>0:return {}
	var pos=_vector(raw.position,1000000.0)
	var direction=_vector(raw.heading,1.001)
	if pos==null or direction==null or absf(pos.y)>2.0 or absf(direction.y)>.01 or absf(direction.length_squared()-1.0)>.01:return {}
	var origin:=Vector3(layout.origin.x,layout.origin.y,layout.origin.z)
	var local:Vector3=pos-origin
	var cell:=Vector2i(floori(local.x/float(layout.tileSize)),floori(local.z/float(layout.tileSize)))
	if cell.x<0 or cell.y<0 or cell.x>=layout.width or cell.y>=layout.height or layout.tiles[cell.y][cell.x]!=0:return {}
	return {"hp":int(raw.hp),"maxHp":max_hp,"position":pos,"heading":direction,"stamina":float(raw.stamina),
		"exhausted":raw.exhausted,"recovery":float(raw.recovery),"potion":float(raw.potion),"resource":float(raw.resource),"attackMode":int(raw.attackMode)}

static func apply_player(p:Player,prepared:Dictionary)->bool:
	if not is_instance_valid(p) or not p.is_node_ready() or prepared.get("maxHp")!=p.health.maximum or not prepared.get("position") is Vector3:return false
	p.global_position=prepared.position
	p.heading=prepared.heading
	p.velocity=Vector3.ZERO
	p.health.current=prepared.hp
	p.stamina=prepared.stamina
	p.sprint_exhausted=prepared.exhausted
	p.sprint_recovery_left=prepared.recovery
	p.potion_cooldown=prepared.potion
	p.abilities.resource=prepared.resource
	p.attack_mode=prepared.attackMode
	p.health.changed.emit(p.health.current,p.health.maximum)
	return true

func has_files()->bool:return _valid_directory and _store.has_files()

func load_latest(battle)->Dictionary:
	if not _valid_directory or not battle.ready():return {}
	for row in _store.candidates():
		var prepared:=prepare(row.profile,battle)
		if prepared.is_empty():continue
		prepared["slot"]=row.slot
		prepared["sequence"]=row.sequence
		return prepared
	return {}

func save(payload:Dictionary,battle)->bool:
	if not _valid_directory or prepare(payload,battle).is_empty():return false
	var prior:=load_latest(battle)
	if prior.is_empty() and has_files():return false
	var normalized=JSON.parse_string(JSON.stringify(payload,"",true,true))
	if not normalized is Dictionary or prepare(normalized,battle).is_empty():return false
	if not _store.save(normalized,int(prior.get("slot",-1))):return false
	var after:=load_latest(battle)
	return not after.is_empty() and after.sequence>prior.get("sequence",0) and after.payload==normalized
