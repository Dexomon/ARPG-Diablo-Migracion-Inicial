extends RefCounted
## Disposable pilot only. World V2 graph/geometry remains canonical; this owns
## one fixed seed/context and visit revision, not campaign access or saves.
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const Cross=preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Hubs=preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const View=preload("res://scripts/world/region_v2_view.gd")
const Population=preload("res://scripts/integration/world_v2_population.gd")
var _current:=""
var _seed:=0
var _level:=0
var _difficulty:=0
var _combat_difficulty:=0
var _revision:=0
var _contexts:Dictionary={}
var _access:Array=[]
var _defeated:Dictionary={}
var _survivors:Dictionary={}

func configure(start:String,seed:int,level:int,difficulty:int,combat_index:int=-1)->bool:
	if not _current.is_empty() or seed<0 or seed>4294967295 or level<1 or level>70 or difficulty<0 or difficulty>3:return false
	var combat:=difficulty if combat_index==-1 else combat_index
	if combat<0 or combat>23 or (combat>3 and (level!=70 or difficulty!=3)):return false
	var contexts:Dictionary={}
	var access:Array=[]
	for row in World.list_regions():
		var meta:=Regions.get_region(row.id)
		if meta.is_empty() or level<meta.minLevel:continue
		contexts[row.id]={"level":mini(level,meta.maxLevel),"difficultyIndex":difficulty}
		access.append(row.id)
	for hub in World.list_hubs():
		if access.has(hub.entryZone):access.append(hub.id)
	if start not in access:return false
	_current=start
	_seed=seed
	_level=level
	_difficulty=difficulty
	_combat_difficulty=combat
	_contexts=contexts
	_access=access
	return true

# Only actual bound player progression can expand access. Contexts already
# assigned never change, so layout/defeat/fog IDs remain stable.
func expand_access(actor:CharacterBody3D,population:Population,view:View)->bool:
	if _current.is_empty() or not is_instance_valid(actor) or not actor.health.alive() or not is_instance_valid(population) or not population.belongs_to(view,actor) or not _matches(view,_current):return false
	return _expand_level(int(actor.progression.snapshot().level))

# While inside a nested expedition, the owner may defer expansion until
# it returns and the normal view/population pair is again authoritative.
func _expand_level(level:int)->bool:
	if level<=_level or level>70:return false
	for row in World.list_regions():
		var meta:=Regions.get_region(row.id)
		if meta.is_empty() or level<meta.minLevel or _contexts.has(row.id):continue
		_contexts[row.id]={"level":mini(level,meta.maxLevel),"difficultyIndex":_difficulty}
		_access.append(row.id)
	for hub in World.list_hubs():
		if _access.has(hub.entryZone) and not _access.has(hub.id):_access.append(hub.id)
	_level=level
	_revision+=1
	return true

func access_snapshot()->Dictionary:
	return {"level":_level,"regions":_contexts.duplicate(true),"accessible":_access.duplicate(),"revision":_revision}

func current()->String:return _current
func difficulty()->int:return _difficulty
func combat_difficulty()->int:return _combat_difficulty
func revision()->int:return _revision
func allows(id:String)->bool:return id in _access
func defeated_for(id:String)->Array:return _defeated.get(id,[]).duplicate()
func survivors_for(id:String)->Dictionary:return _survivors.get(id,{}).duplicate(true)

func layout_for(id:String)->Dictionary:
	if id not in _access:return {}
	if not World.get_hub(id).is_empty():return Hubs.generate_hub(id,_seed)
	var c:Dictionary=_contexts[id]
	return Fixture.layout(id,_seed,c.level,c.difficultyIndex)

func _matches(view:View,id:String)->bool:
	if not is_instance_valid(view):return false
	var ctx:=view.context()
	if ctx.get("zoneId")!=id or ctx.get("seed")!=_seed:return false
	if not World.get_hub(id).is_empty():return ctx.level==int(World.get_hub(id).actIndex)*14+1 and ctx.difficultyIndex==0
	var c:Dictionary=_contexts.get(id,{})
	return not c.is_empty() and ctx.level==c.level and ctx.difficultyIndex==c.difficultyIndex

func quote(view:View,actor:CharacterBody3D)->Dictionary:
	if not _matches(view,_current) or not is_instance_valid(actor) or not actor.is_inside_tree() or not actor.health.alive():return {}
	var gate:=view.gate_near(actor.global_position)
	var dest:=str(gate.get("toZone",""))
	if dest not in _access:return {}
	var e:=Cross.edge(_current,dest,str(gate.get("gateId","")),_seed,_level,_access,_contexts)
	if e.is_empty() or not e.get("geometryComplete",false) or e.get("legacyBoundary",true):return {}
	if e.departure!={"x":gate.x,"y":gate.y}:return {}
	return {"revision":_revision,"from":_current,"to":dest,"gateId":e.gateId,"arrival":e.arrival.duplicate(true)}

func commit(q:Dictionary,source:View,actor:CharacterBody3D,old_population:Population,destination:View,new_population:Population)->bool:
	if q.is_empty() or q!=quote(source,actor) or not _matches(destination,q.to):return false
	if not is_instance_valid(old_population) or not old_population.belongs_to(source,actor) or not old_population.inspection().balanced:return false
	if not is_instance_valid(new_population) or not new_population.belongs_to(destination,actor) or not new_population.inspection().balanced:return false
	if new_population.defeated_ids()!=defeated_for(q.to) or new_population.survivor_states()!=survivors_for(q.to):return false
	var pos:=destination.cell_at(destination.arrival_position())
	if pos!=Vector2i(q.arrival.x,q.arrival.y):return false
	_defeated[_current]=old_population.defeated_ids()
	_survivors[_current]=old_population.survivor_states()
	_current=q.to
	_revision+=1
	return true
