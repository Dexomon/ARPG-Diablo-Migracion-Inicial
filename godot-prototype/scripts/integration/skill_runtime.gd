extends Node
## A's pilot adapters for source mechanics; unsupported variants never spend.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Combat = preload("res://scripts/combat.gd")
const PIXELS_PER_METER := 32.0
const MAX_FLIGHTS := 64
var player
var loadout
var _cooldowns: Dictionary = {}
var _flights: Array[Dictionary] = []
var shield := 0
var shield_time := 0.0
var inv_time := 0.0

static func supported(skill: Dictionary,rune: Dictionary = {}) -> bool:
	if skill.is_empty(): return false
	var p: Dictionary = skill.legacyParams
	if p.has("fx") or p.has("ch") or p.has("mx") or p.has("el"): return false
	if skill.type not in ["aoe","dash","proj","fan","heal","shield"]: return false
	if not rune.is_empty():
		if not rune.behavior.is_empty() or not rune.element.is_empty(): return false
		for key in rune.modifiers:
			if key not in ["m","r","cost","cd","dur","inv"]: return false
			if key=="dur" and skill.type!="shield" or key=="inv" and skill.type!="dash": return false
	return true

func configure(actor, authority) -> void:
	player=actor
	loadout=authority

func inspection(slot: int) -> Dictionary:
	var state: Dictionary=loadout.snapshot()
	var id: String=state.slots[slot]
	var stats: Dictionary=player.stat_preview.get("effective",{})
	var q: Dictionary=loadout.quote(slot,{"resource":player.abilities.resource,"cooldownRemaining":_cooldowns.get(id,0.0),"costReduction":stats.get("resourceCost",0.0),"cooldownReduction":stats.get("cooldown",0.0)})
	q["remaining"]=_cooldowns.get(id,0.0)
	if not supported(q.effectSpec.get("skill",{}),q.effectSpec.get("rune",{})):
		q.allowed=false
		if q.reason!="locked": q.reason="pending"
	return q

func cast(slot: int) -> bool:
	if slot<0 or slot>=6 or not player.active or player.inventory_open or player.attack_timer>0 or player.dodge_timer>0 or player.skill_timer>0: return false
	var q:=inspection(slot)
	if not q.allowed: return false
	var s: Dictionary=q.effectSpec.skill
	var mods: Dictionary=q.effectSpec.rune.get("modifiers",{})
	var p: Dictionary=s.legacyParams
	var coeff: float=s.coefficient*mods.get("m",1.0)
	var radius: float=p.get("r",0.0)*mods.get("r",1.0)/PIXELS_PER_METER
	var origin: Vector3=player.global_position
	var aim: Vector3=player.heading
	var nearest = _nearest(origin,10.0)
	if is_instance_valid(nearest):
		aim=nearest.global_position-origin
		aim.y=0
		if aim.length_squared()>.00001: aim=aim.normalized()
		else: aim=player.heading
	var stats: Dictionary=player.stat_preview.effective.duplicate(true)
	var contextual: Dictionary=player.combat_stats_provider.call({"area":true} if s.type in ["aoe","dash","fan"] else {"singleTarget":true}) if player.combat_stats_provider.is_valid() else {}
	if not contextual.is_empty(): stats=contextual.effective
	# Preflight before accounting; projectile cap refuses entire cast.
	if s.type in ["proj","fan"] and _flights.size()+int(p.get("k",1))>MAX_FLIGHTS: return false
	if s.type=="heal" and player.health.current==player.health.maximum: return false
	player.abilities.resource-=q.cost
	_cooldowns[s.id]=q.cooldownSeconds
	player.skill_timer=.35
	match s.type:
		"aoe":
			var center: Vector3=nearest.global_position if p.get("at",0) and is_instance_valid(nearest) else origin
			player._report_strike(_area(center,radius,coeff,stats,p.get("slow",0)!=0))
			_flash(center,radius)
		"dash":
			player.move_and_collide(aim*float(p.dist)/PIXELS_PER_METER)
			var duration: float=p.get("inv",0.0)+mods.get("inv",0.0)
			if duration>0: inv_time=maxf(inv_time,duration)
			if coeff>0:
				player._report_strike(_area(player.global_position,radius,coeff,stats,false))
				_flash(player.global_position,radius)
		"proj","fan":
			var count:=int(p.get("k",1))
			for i in count:
				_launch(origin,aim.rotated(Vector3.UP,(i-(count-1)/2.0)*.18),coeff,radius,p.get("pierce",0)!=0,stats)
		"heal": player.health.heal(maxi(1,roundi(player.health.maximum*p.pct)))
		"shield":
			shield=roundi(player.health.maximum*.3)
			shield_time=p.dur*mods.get("dur",1.0)
	player.visual.play("attack",true,.35)
	return true

func _nearest(center: Vector3,max_range: float):
	var best=max_range*max_range
	var found=null
	for mob in get_tree().get_nodes_in_group("enemies"):
		if not mob.health.alive() or not Combat.clear_path(player,mob): continue
		var delta: Vector3=mob.global_position-center
		delta.y=0
		if delta.length_squared()<best:
			best=delta.length_squared()
			found=mob
	return found

func _hit(mob,coefficient: float,stats: Dictionary) -> bool:
	var q: Dictionary=player.combat_bridge.outgoing_coefficient(stats,coefficient,float(player.rng.randi())/4294967296.0)
	if q.is_empty(): return false
	var ok: bool=mob.receive_hit(q.damage)
	if ok: player.last_combat_event="Crítico · %d"%q.damage if q.critical else "Habilidad · %d"%q.damage
	return ok
func _area(center: Vector3, radius: float, coeff: float,stats: Dictionary,slow: bool) -> int:
	var count:=0
	for mob in get_tree().get_nodes_in_group("enemies"):
		if not mob.health.alive(): continue
		var offset: Vector3=mob.global_position-center
		offset.y=0
		if offset.length()<=radius and _clear_area_path(center,mob.global_position) and _hit(mob,coeff,stats):
			count+=1
			if slow: mob.skill_slow=maxf(mob.skill_slow,2.5)
	return count
func _clear_area_path(origin:Vector3,target:Vector3)->bool:
	origin.y=.5
	target.y=.5
	if origin.distance_squared_to(target)<.00001: return true
	var query:=PhysicsRayQueryParameters3D.create(origin,target,1)
	return player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
func _flash(center: Vector3,radius: float) -> void:
	var fx=preload("res://scripts/abilities/feedback.gd").new()
	add_child(fx)
	fx.top_level=true
	fx.global_position=center
	fx.flash(Color("#b8daef"),maxf(.15,radius))
	get_tree().create_timer(.35,false).timeout.connect(fx.queue_free)
func _launch(origin:Vector3,direction:Vector3,coeff:float,radius:float,pierce:bool,stats:Dictionary) -> void:
	var mesh:=MeshInstance3D.new()
	var ball:=SphereMesh.new()
	ball.radius=.11
	ball.height=.22
	mesh.mesh=ball
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#f0c989")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override=mat
	add_child(mesh)
	mesh.top_level=true
	mesh.global_position=origin+Vector3(0,.6,0)
	_flights.append({"mesh":mesh,"direction":direction,"coeff":coeff,"radius":radius,"pierce":pierce,"stats":stats,"life":1.2,"excluded":Array([],TYPE_RID,"",null)})
func tick(delta:float) -> void:
	for key in _cooldowns.keys():
		_cooldowns[key]=maxf(0,_cooldowns[key]-delta)
		if _cooldowns[key]<=0: _cooldowns.erase(key)
	shield_time=maxf(0,shield_time-delta)
	if shield_time==0: shield=0
	inv_time=maxf(0,inv_time-delta)
	for i in range(_flights.size()-1,-1,-1):
		var f:Dictionary=_flights[i]
		var from:Vector3=f.mesh.global_position
		var to:Vector3=from+f.direction*(360.0/PIXELS_PER_METER)*minf(delta,f.life)
		var query:=PhysicsRayQueryParameters3D.create(from,to,5)
		query.exclude=f.excluded
		var impact:Dictionary=player.get_world_3d().direct_space_state.intersect_ray(query)
		var expired:=false
		if not impact.is_empty():
			var mob=impact.collider
			if is_instance_valid(mob) and mob.is_in_group("enemies") and mob.health.alive():
				if f.pierce:
					_hit(mob,f.coeff,f.stats)
					f.excluded.append(mob.get_rid())
				else:
					if f.radius>0:
						_area(impact.position,f.radius,f.coeff,f.stats,false)
						_flash(impact.position,f.radius)
					else: _hit(mob,f.coeff,f.stats)
					expired=true
			else: expired=true
		f.mesh.global_position=to
		f.life-=delta
		if expired or f.life<=0:
			f.mesh.queue_free()
			_flights.remove_at(i)
func absorb(amount:int)->int:
	var absorbed:=mini(shield,maxi(0,amount))
	shield-=absorbed
	return amount-absorbed
func clear_flights() -> void:
	for f in _flights:
		if is_instance_valid(f.mesh): f.mesh.queue_free()
	_flights.clear()
func reset() -> void:
	clear_flights()
	_cooldowns.clear()
	shield=0
	shield_time=0
	inv_time=0
