extends Node
## Transient V2 pilot. Real Enemy nodes, canonical Balance profiles, one
## population provider. No account, rewards, save, campaign or travel authority.
signal encounter_started(title: String, hint: String, count: int)
signal encounter_cleared(title: String, count: int)
const Rhythm = preload("res://scripts/expeditions_c/encounter_rhythm.gd")
const Formation = preload("res://scripts/expeditions_c/formation.gd")
const Member = preload("res://scripts/expeditions_c/pack_member.gd")
const TrailIndex = preload("res://scripts/integration/population_trail_index.gd")
var _pending_trail := TrailIndex.new()
var tactics_enabled := false
var _squads := {}
var _rhythm_clock := {"time":0.0}
var _last_contact := -INF
signal member_defeated(id:String)
signal defeat_recorded(event:Dictionary)
signal reward_confirmed(event:Dictionary,profile:Dictionary,difficulty:int)
const Enemy=preload("res://scripts/enemy.gd")
const View=preload("res://scripts/world/region_v2_view.gd")
const RegionBridge=preload("res://scripts/integration/region_scene_bridge.gd")
const RADIUS:=68.0
const BATCH:=32
const INTERVAL:=.20
# Index every pending member, not just a pack centroid. Restored survivors
# can be farther apart than the original formation.
const BUCKET_SIZE:=32.0
var _buckets:Dictionary={}
var _group_buckets:Dictionary={}
var _fallback_positions:Dictionary={}
var _last_candidates:=0
var _last_distance_checks:=0
var _view:View
var _target:CharacterBody3D
var _pending:Dictionary={}
var _live:Dictionary={}
var _dead:Dictionary={}
var _restoring:Dictionary={}
var _group_of:Dictionary={}
var _profiles:Dictionary={}
var _live_groups:Dictionary={}
var _total:=0
var _timer:=0.0
var _last_batch:=0
var _peak:=0
var _configured:=false
var _combat_difficulty:=0

static func pack_key(id:String,zone:String)->String:
	if id=="guardian-v2/"+zone:return id
	var parts:=id.split("/")
	if parts.size()!=4 or parts[0]!="pack-v2" or parts[1]!=zone or not parts[2].is_valid_int() or not parts[3].is_valid_int():return ""
	return "pack-v2/%s/%s"%[zone,parts[2]]

# Shared by the live population and the world checkpoint decoder. The
# canonical battle profile, affixes and creature record determine HP/shields.
static func validate_survivor_profile(saved:Dictionary,id:String,archetype:String,creature:Dictionary,profile:Dictionary)->bool:
	if profile.get("archetype")!=archetype or float(profile.get("health",0))<1:return false
	var boss_actor:=archetype=="jefe"
	var affixes:Dictionary={} if boss_actor else Enemy.EliteAffixes.select(id,profile)
	var hp_max:=roundi(float(roundi(profile.health))*float(Enemy.EliteAffixes.factors(affixes).health))
	if creature.get("wanderingBoss",false):hp_max*=3
	return Enemy.validate_v2_survivor(saved,hp_max,boss_actor,Enemy.regional_shield_eligible(id))

func configure(view:View,target:CharacterBody3D,battle,initial_defeated:Array=[],initial_survivors:Dictionary={},combat_index:int=-1)->bool:
	if _configured or is_inside_tree() or not is_instance_valid(view) or not view.is_node_ready() or not is_instance_valid(target) or not target.is_node_ready() or not battle.ready():return false
	var p:=view.projection_snapshot()
	if not p.get("ok",false) or p.get("populationProvider","")!="v2_exact_members":return false
	var combat:int=int(p.layout.difficultyIndex) if combat_index==-1 else combat_index
	if combat<0 or combat>23 or (combat>3 and target.progression.snapshot().level!=70):return false
	var by_type:Dictionary={}
	for key in p.requiredProfiles:
		var profile:Dictionary=battle.encounter(p.layout.level,combat,key)
		if profile.is_empty() or profile.get("level")!=p.layout.level or profile.get("difficultyIndex")!=combat or profile.get("archetype")!=key or float(profile.get("health",0))<1 or float(profile.get("damage",0))<1:return false
		by_type[key]=profile
	var groups:Dictionary={}
	var indexed:Dictionary={}
	for row in p.members:
		var id:String=row.id
		var key:=pack_key(id,p.layout.zoneId)
		if key.is_empty() or indexed.has(id) or not p.creatures.has(id) or not by_type.has(row.archetype):return false
		if not groups.has(key):groups[key]=[]
		groups[key].append({"spawn":row,"pos":view.position_for(row),"creature":p.creatures[id]})
		indexed[id]=key
	for key in groups:
		var size:int=groups[key].size()
		if key.begins_with("guardian-v2/"):
			if size!=1 or groups[key][0].spawn.archetype!="jefe":return false
		elif size<6 or size>15:return false
	var restored:Dictionary={}
	for id in initial_defeated:
		if not id is String or not indexed.has(id) or restored.has(id):return false
		restored[id]=true
	var checked:Dictionary={}
	for key in groups:
		for row in groups[key]:
			var id:String=row.spawn.id
			if not initial_survivors.has(id):continue
			if restored.has(id) or not initial_survivors[id] is Dictionary:return false
			var saved:Dictionary=initial_survivors[id]
			if not validate_survivor_profile(saved,id,row.spawn.archetype,row.creature,by_type[row.spawn.archetype]):return false
			if not view.walkable(view.cell_at(saved.position)) or absf(saved.position.y)>2.0:return false
			checked[id]=saved.duplicate(true)
			row.pos=saved.position
	if checked.size()!=initial_survivors.size():return false
	_restoring=checked
	for key in groups.keys():
		var survivors:Array=[]
		for row in groups[key]:
			if not restored.has(row.spawn.id):survivors.append(row)
		if survivors.is_empty():groups.erase(key)
		else:groups[key]=survivors
	_dead=restored
	_view=view
	_target=target
	_pending=groups
	_build_pending_index()
	for member in p.members:_fallback_positions[member.id]=view.position_for(member)
	_group_of=indexed
	_profiles=by_type
	_combat_difficulty=combat
	_total=indexed.size()
	_configured=true
	return true

func _physics_process(delta:float)->void:
	if not _configured or get_tree().paused:return
	if tactics_enabled:
		_rhythm_clock.time += delta
	_timer-=delta
	if _timer<=0.0:tick()

static func _bucket(pos:Vector3)->Vector2i:
	return Vector2i(floori(pos.x/BUCKET_SIZE),floori(pos.z/BUCKET_SIZE))

func _build_pending_index()->void:
	_buckets.clear()
	_group_buckets.clear()
	_pending_trail.clear()
	for key in _pending:
		_pending_trail.add_group(key,_pending[key],_view.cell_at)
		var cells:Dictionary={}
		for row in _pending[key]:
			var cell:=_bucket(row.pos)
			if cells.has(cell):continue
			cells[cell]=true
			if not _buckets.has(cell):_buckets[cell]={}
			_buckets[cell][key]=true
		_group_buckets[key]=cells

func _remove_pending_index(key:String)->void:
	_pending_trail.remove_group(key)
	for cell in _group_buckets.get(key,{}):
		_buckets[cell].erase(key)
		if _buckets[cell].is_empty():_buckets.erase(cell)
	_group_buckets.erase(key)

# Broad-phase uses XZ only, then exact 3D squared distance and the original
# stable tie-break. Hence activation and order remain identical to full scan.
func _nearby_pending(origin:Vector3)->Array[Dictionary]:
	var nearby:Array[Dictionary]=[]
	_last_candidates=0
	_last_distance_checks=0
	if not origin.is_finite():return nearby
	var low:=_bucket(origin-Vector3(RADIUS,0,RADIUS))
	var high:=_bucket(origin+Vector3(RADIUS,0,RADIUS))
	var keys:Dictionary={}
	for x in range(low.x,high.x+1):
		for z in range(low.y,high.y+1):
			for key in _buckets.get(Vector2i(x,z),{}):keys[key]=true
	_last_candidates=keys.size()
	for key in keys:
		var distance:=INF
		for row in _pending[key]:
			_last_distance_checks+=1
			distance=minf(distance,origin.distance_squared_to(row.pos))
		if distance<=RADIUS*RADIUS:nearby.append({"key":key,"distance":distance})
	nearby.sort_custom(func(a,b):return a.distance<b.distance if a.distance!=b.distance else a.key<b.key)
	return nearby

func tick()->int:
	_last_batch=0
	_last_candidates=0
	_last_distance_checks=0
	if not _configured or not is_inside_tree() or get_tree().paused or not is_instance_valid(_target) or not _target.health.alive():return 0
	_timer=INTERVAL
	var origin:=_target.global_position
	for actor in _live.values():
		if is_instance_valid(actor) and actor.health.alive():actor.update_region_dormancy(origin)
	_refresh_auras()
	var nearby:=_nearby_pending(origin)
	for group in nearby:
		var rows:Array=_pending[group.key]
		if _last_batch+rows.size()>BATCH:continue
		# Whole pack or defer; never partial activation.
		if group.key.begins_with("pack-v2/"):
			var occupied: Array[Vector3] = [origin]
			for saved in _restoring.values(): occupied.append(saved.position)
			for actor in _live.values():
				if is_instance_valid(actor): occupied.append(actor.global_position)
			var plan := Formation.arrange(group.key, rows, _view.context().seed, _view.tile_size, _restoring, occupied)
			if plan.is_empty(): continue
			if tactics_enabled:
				_squads[group.key] = {"awake":false, "losses":0, "plan":plan, "sizeAtEntry":rows.size(),
					"clock":_rhythm_clock, "contactAt":0.0, "overlap":false}
		_remove_pending_index(group.key)
		_pending.erase(group.key)
		for row in rows:_spawn(row)
		_last_batch+=rows.size()
		if _last_batch==BATCH:break
	_peak=maxi(_peak,_live.size())
	return _last_batch

func _spawn(row:Dictionary)->void:
	var spawn:Dictionary=row.spawn
	var id:String=spawn.id
	var key:String=_group_of[id]
	var actor: Enemy
	if _squads.has(key):
		var member := Member.new()
		member.squad = _squads[key]
		var lane: Dictionary = member.squad.plan.lanes[id]
		member.wing = lane.side
		member.delay_ms = lane.delayMs
		member.patrol = lane.patrol
		member.contact.connect(_contact)
		actor = member
	else:
		actor = Enemy.new()
	actor.boss=spawn.archetype=="jefe"
	actor.target=_target
	actor.position=row.pos
	actor.creature_content=row.creature.duplicate(true)
	actor.encounter_profile=_profiles[spawn.archetype].duplicate(true)
	actor.path_provider=_view.next_waypoint
	actor.set_meta("region_spawn_id",id)
	actor.phases_enabled=actor.boss
	if not actor.boss:
		actor.shield_enabled=Enemy.regional_shield_eligible(id)
		actor.regional_leader=Enemy.leader_eligible(id,actor.encounter_profile)
		actor.elite_affixes=Enemy.EliteAffixes.select(id,actor.encounter_profile)
	actor.defeated.connect(_on_defeat.bind(id))
	actor.regional_hit.connect(_alert_pack)
	if not _live_groups.has(key):_live_groups[key]=[]
	_live_groups[key].append(id)
	_live[id]=actor
	_view.add_child(actor)
	if _restoring.has(id):
		var saved:Dictionary=_restoring[id]
		if not actor.restore_v2_survivor(saved):push_error("Validated survivor restore rejected: "+id)
		_restoring.erase(id)

func _on_defeat(actor:Node3D,id:String)->void:
	if _live.get(id)!=actor or _dead.has(id):return
	_live.erase(id)
	_dead[id]=true
	var key:String=_group_of[id]
	_live_groups[key].erase(id)
	if _squads.has(key):
		_wake_squad(key)
		_squads[key].losses += 1
	if _live_groups[key].is_empty():
		_live_groups.erase(key)
		if _squads.has(key):
			var finished: Dictionary = _squads[key]
			_squads.erase(key)
			encounter_cleared.emit(finished.plan.title,finished.losses)
	member_defeated.emit(id)
	var profile:Dictionary=actor.encounter_profile
	var archetype:String=profile.archetype
	var event:Dictionary={"id":"region/"+id,"archetype":archetype,"activityId":"region","level":int(profile.level),"elite":archetype=="élite"}
	defeat_recorded.emit(event.duplicate(true))
	reward_confirmed.emit(event,profile.duplicate(true),_combat_difficulty)

func _contact(actor: Node3D) -> void:
	var id: String = actor.get_meta("region_spawn_id","")
	if _live.get(id) == actor:
		_wake_squad(_group_of[id])

func _wake_squad(key: String) -> void:
	var squad: Dictionary = _squads[key]
	if squad.awake:
		return
	squad.awake = true
	squad.contactAt = _rhythm_clock.time
	squad.overlap = squad.contactAt - _last_contact < Rhythm.OVERLAP_WINDOW
	_last_contact = squad.contactAt
	var hint: String = "Otro grupo entra en combate" if squad.overlap else squad.plan.hint
	encounter_started.emit(squad.plan.title,hint,squad.sizeAtEntry)

func _alert_pack(actor:Node3D)->void:
	if not is_instance_valid(_target):return
	var id:String=str(actor.get_meta("region_spawn_id",""))
	if _live.get(id)!=actor:return
	if _squads.has(_group_of[id]):
		_contact(actor)
		return
	for other in _live_groups.get(_group_of[id],[]):
		var ally=_live.get(other)
		if is_instance_valid(ally) and ally!=actor:ally.alert_region(_target.global_position)

func _refresh_auras()->void:
	for key in _live_groups:
		var actors:Array=_live_groups[key]
		for id in actors:
			var actor=_live.get(id)
			if not is_instance_valid(actor) or not actor.health.alive():continue
			if actor.boss or actor.regional_leader or actor.region_dormant():
				actor.set_aura_source(null)
				continue
			var family:=RegionBridge.faction(str(actor.creature_content.creatureId))
			var best:=Enemy.AURA_RADIUS*Enemy.AURA_RADIUS
			var nearest:Node3D=null
			if family>=0:
				for other in actors:
					var leader=_live.get(other)
					if not is_instance_valid(leader) or not leader.regional_leader or not leader.health.alive() or leader.region_dormant():continue
					if RegionBridge.faction(str(leader.creature_content.creatureId))!=family:continue
					var d:float=actor.global_position.distance_squared_to(leader.global_position)
					if d<=best:
						best=d
						nearest=leader
			actor.set_aura_source(nearest)

func survivor_states()->Dictionary:
	var result:=_restoring.duplicate(true)
	for id in _live:
		var actor=_live[id]
		if not is_instance_valid(actor) or not actor.health.alive():continue
		var row:Dictionary=actor.v2_survivor_state()
		if not _view.walkable(_view.cell_at(row.position)):
			# Collision recovery: nearest canonical spawn position, not an invalid wall cell.
			row.position=_fallback_positions[id]
		result[id]=row
	return result

func defeated_ids()->Array:
	return _dead.keys().duplicate()

func belongs_to(view:View,target:CharacterBody3D)->bool:
	return _configured and _view==view and _target==target

func inspection()->Dictionary:
	var pending:=0
	for rows in _pending.values():pending+=rows.size()
	var active:=0
	var dormant:=0
	var invalid:=0
	for actor in _live.values():
		if not is_instance_valid(actor) or not actor.health.alive():invalid+=1
		elif actor.region_dormant():dormant+=1
		else:active+=1
	return {"configured":_configured,"total":_total,"pending":pending,"pendingGroups":_pending.size(),"active":active,"dormant":dormant,"dead":_dead.size(),"lastBatch":_last_batch,"peak":_peak,"pendingBuckets":_buckets.size(),"candidateGroups":_last_candidates,"distanceChecks":_last_distance_checks,"balanced":invalid==0 and pending+active+dormant+_dead.size()==_total,"rewardEnabled":false,"combatDifficultyIndex":_combat_difficulty}

# A fresh list of target cells for the expedition compass. Never activate a
# distant pack to find it. Use its reserved cell until its actors are live.
func trail_cells(archetype: String = "") -> Dictionary:
	var cells := _pending_trail.cells(archetype)
	for actor in _live.values():
		if is_instance_valid(actor) and actor.health.alive():
			if archetype.is_empty() or actor.encounter_profile.get("archetype") == archetype:
				cells[_view.cell_at(actor.global_position)] = true
	return cells
