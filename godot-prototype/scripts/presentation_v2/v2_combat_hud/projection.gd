extends RefCounted
const SkillCatalog=preload("res://scripts/abilities/catalog.gd")
const Layout=preload("res://scripts/presentation_v2/target_hud_layout/layout.gd")
const Guardian=preload("res://scripts/presentation_v2/guardian_phase_snapshot_view/view.gd")
## Observer for legacy 1/2 slots actually used by World V2 pilot 095A.
static func observe(player, population, target_snapshot:Dictionary={})->Dictionary:
	if not is_instance_valid(player) or not is_instance_valid(population) or player.skill_runtime!=null:return {}
	var skills:Array[Dictionary]=[]
	if player.skill_ids.size()!=2:return {}
	for i in range(2):
		var id:String=player.skill_ids[i]
		var skill:=SkillCatalog.get_skill(id)
		var quote:Dictionary=player.abilities.inspection(id)
		if skill.is_empty() or quote.is_empty() or skill.cls!=player.character_class:return {}
		skills.append({"slot":i+1,"id":id,"name":skill.name,"cost":quote.cost,"remaining":quote.remaining,"resourceReady":quote.ready})
	return project({"confirmed":true,"level":player.progression.snapshot().level,"class":player.character_class,"hp":player.health.current,"hpMax":player.health.maximum,"resource":player.abilities.resource,"resourceMax":player.abilities.maximum,"stamina":player.stamina,"staminaMax":100.0,"busy":player.attack_timer>0 or player.skill_timer>0 or player.dodge_timer>0 or player.inventory_open or not player.active,"skills":skills,"population":population.inspection(),"target":target_snapshot})
static func project(s:Dictionary)->Dictionary:
	if s.get("confirmed")!=true or not s.get("skills") is Array or s.skills.size()!=2 or not s.get("population") is Dictionary:return {}
	for key in ["hp","hpMax","resource","resourceMax","stamina","staminaMax","level"]:
		var v=s.get(key)
		if not (v is int or v is float) or not is_finite(float(v)) or v<0:return {}
	if s.hpMax<=0 or s.hp>s.hpMax or s.resourceMax<=0 or s.resource>s.resourceMax or s.staminaMax<=0 or s.stamina>s.staminaMax:return {}
	var rows:Array[Dictionary]=[]
	for i in range(2):
		var row=s.skills[i]
		if not row is Dictionary or row.get("slot")!=i+1 or not row.get("name") is String or not row.get("resourceReady") is bool:return {}
		var left=row.get("remaining")
		var cost=row.get("cost")
		if not (left is int or left is float) or not (cost is int or cost is float) or not is_finite(float(left)) or not is_finite(float(cost)) or left<0 or cost<0:return {}
		rows.append({"key":str(i+1),"name":row.name,"caption":"%.1fs"%left if left>0 else ("Coste/recarga OK" if row.resourceReady else "No disponible"),"cost":cost})
	var pop:Dictionary=s.population
	for key in ["active","dormant","pending","dead"]:
		if not pop.get(key) is int or pop[key]<0:return {}
	var target:Dictionary={}
	var t=s.get("target",{})
	if t is Dictionary and t.get("confirmed")==true and t.get("inspection") is Dictionary:
		var info:Dictionary=t.inspection
		if info.get("boss")==true:target=Guardian.project(info)
		elif info.get("name") is String and info.get("hp") is int and info.get("maxHp") is int and info.hp>=0 and info.maxHp>0 and info.hp<=info.maxHp:
			target={"name":info.name,"phase":"","shield":"","warning":""}
	return {"hp":s.hp,"hpMax":s.hpMax,"resource":s.resource,"resourceMax":s.resourceMax,"stamina":s.stamina,"staminaMax":s.staminaMax,"level":s.level,"class":str(s.get("class","")),"skills":rows,"busy":s.get("busy")==true,"population":pop.duplicate(true),"target":target,"pilot":true}
static func placement(viewport:Vector2,target_height:float)->Dictionary:
	return Layout.plan(viewport,target_height,0,96,0)
