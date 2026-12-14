extends RefCounted
const HUD=preload("res://scripts/presentation_v2/v2_combat_hud/projection.gd")
const Dungeon=preload("res://scripts/presentation_v2/v2_nested_dungeon_ux/projection.gd")
const Rift=preload("res://scripts/presentation_v2/v2_live_rift_progress_qa/qa.gd")
const Catalog=preload("res://scripts/abilities/catalog.gd")
const Guardian=preload("res://scripts/presentation_v2/guardian_phase_snapshot_view/view.gd")
## Region delegates to 097D. Nested scopes do not fabricate regional population.
static func observe(scope:String,player,population,nested:Dictionary={},interaction:String="",return_confirmed:bool=false,target:Dictionary={})->Dictionary:
	if not is_instance_valid(player) or player.skill_runtime!=null or player.skill_ids.size()!=2:return {}
	if scope in ["region","hub"]:
		var r:=HUD.observe(player,population,target)
		if r.is_empty():return {}
		r["scope"]=scope
		r["objective"]={}
		return r
	var objective:Dictionary={}
	if scope=="dungeon":
		objective=Dungeon.project(nested,str(nested.get("runId","")),interaction,return_confirmed)
	elif scope=="rift":objective=Rift.inspect(nested,true)
	else:return {}
	if objective.is_empty():return {}
	var skills:Array[Dictionary]=[]
	for i in range(2):
		var id:String=player.skill_ids[i]
		var skill:=Catalog.get_skill(id)
		var q:Dictionary=player.abilities.inspection(id)
		if skill.is_empty() or q.is_empty() or skill.cls!=player.character_class:return {}
		skills.append({"slot":i+1,"name":skill.name,"cost":q.cost,"remaining":q.remaining,"ready":q.ready})
	var snapshot:Dictionary={"hp":player.health.current,"hpMax":player.health.maximum,"resource":player.abilities.resource,"resourceMax":player.abilities.maximum,"stamina":player.stamina,"staminaMax":100.0,"level":player.progression.snapshot().level,"class":player.character_class,"busy":player.attack_timer>0 or player.skill_timer>0 or player.dodge_timer>0 or player.inventory_open or not player.active,"skills":skills}
	return project_nested(scope,snapshot,objective,target)
static func project_nested(scope:String,p:Dictionary,objective:Dictionary,target:Dictionary={})->Dictionary:
	if scope not in ["dungeon","rift"] or objective.is_empty() or not p.get("skills") is Array or p.skills.size()!=2:return {}
	for k in ["hp","hpMax","resource","resourceMax","stamina","staminaMax","level"]:
		var n=p.get(k)
		if not (n is int or n is float) or not is_finite(float(n)) or n<0:return {}
	if p.hpMax<=0 or p.hp>p.hpMax or p.resourceMax<=0 or p.resource>p.resourceMax or p.staminaMax<=0 or p.stamina>p.staminaMax:return {}
	var rows:Array[Dictionary]=[]
	for i in range(2):
		var skill=p.skills[i]
		if not skill is Dictionary or skill.get("slot")!=i+1 or not skill.get("name") is String or not skill.get("ready") is bool:return {}
		var cost=skill.get("cost")
		var remaining=skill.get("remaining")
		if not (cost is int or cost is float) or not (remaining is int or remaining is float) or not is_finite(float(cost)) or not is_finite(float(remaining)) or cost<0 or remaining<0:return {}
		rows.append({"key":str(i+1),"name":skill.name,"cost":cost,"caption":"%.1fs"%remaining if remaining>0 else ("Coste/recarga OK" if skill.ready else "No disponible")})
	var display_target:Dictionary={}
	if target.get("confirmed")==true and target.get("inspection") is Dictionary:
		var info:Dictionary=target.inspection
		if info.get("boss")==true:display_target=Guardian.project(info)
		elif info.get("name") is String:display_target={"name":info.name}
	var result:=p.duplicate(true)
	result["scope"]=scope
	result["objective"]=objective.duplicate(true)
	result["skills"]=rows
	result["target"]=display_target
	result["pilot"]=true
	# Region counts intentionally absent in nested activities.
	result.erase("population")
	return result
static func placement(viewport:Vector2,target_height:float,objective_height:float)->Dictionary:
	return HUD.Layout.plan(viewport,target_height,objective_height,96,0)
