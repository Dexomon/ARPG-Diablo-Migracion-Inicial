extends Node
## A's pilot adapters for source mechanics; unsupported variants never spend.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Specs=preload("res://scripts/skill_execution_core/execution_spec.gd")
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

var buff_time:=0.0
var _clock:=0.0
var _jobs:Array[Dictionary]=[]
var _zones:Array[Dictionary]=[]
var _allies:Array[Dictionary]=[]
var _dots:Dictionary={}
const MAX_JOBS:=256
const MAX_ZONES:=32
const MAX_ALLIES:=24

static func supported(skill:Dictionary,rune:Dictionary={}) -> bool:
	return Specs.supports(skill,rune)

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
	var plan:=Specs.compose(q.skillId,q.runeIndex)
	var p:Dictionary=plan.legacyParams
	# Reserve worst-case scheduled/actor/flight capacity before payment.
	if _jobs.size()>MAX_JOBS-48 or _zones.size()>MAX_ZONES-4 or _allies.size()>MAX_ALLIES-4 or _flights.size()>MAX_FLIGHTS-16: return false
	if plan.kind=="heal" and plan.fx.is_empty() and plan.behavior.is_empty() and player.health.current==player.health.maximum: return false
	player.abilities.resource-=q.cost
	_cooldowns[q.skillId]=q.cooldownSeconds
	player.skill_timer=.35
	_execute(plan)
	player.visual.play("attack",true,.35)
	return true

func _context(kind:String)->Dictionary:
	var origin:Vector3=player.global_position
	var nearest=_nearest(origin,10.0)
	var aim:Vector3=player.heading
	if is_instance_valid(nearest):
		aim=nearest.global_position-origin
		aim.y=0
		aim=aim.normalized() if aim.length_squared()>.00001 else player.heading
	var stats:Dictionary=player.stat_preview.effective.duplicate(true)
	var contextual:Dictionary=player.combat_stats_provider.call({"area":true} if kind not in ["proj","beam"] else {"singleTarget":true}) if player.combat_stats_provider.is_valid() else {}
	if not contextual.is_empty(): stats=contextual.effective.duplicate(true)
	var level:int=player.progression.snapshot().level
	return {"origin":origin,"target":nearest.global_position if is_instance_valid(nearest) else origin,"aim":aim,"stats":stats,"power":1.0+.6*log(1.0+level/30.0)/log(2.0)}

func _execute(plan:Dictionary,echo:bool=false)->void:
	var p:Dictionary=plan.legacyParams
	var c:=_context(plan.kind)
	var coeff:float=p.get("m",0.0)
	var radius:float=p.get("r",0.0)/PIXELS_PER_METER
	var origin:Vector3=c.origin
	if plan.skill.type=="buff":
		buff_time=maxf(buff_time,float(p.get("dur",0)))
	if p.has("mx"):
		_special(plan.kind,c,c.power*plan.powerScale,p)
	else:
		match plan.kind:
			"aoe":
				var center:Vector3=c.target if p.get("at",0) else origin
				_burst(center,radius,coeff,c.stats,"",bool(p.get("slow",0)))
			"dash":
				player.move_and_collide(c.aim*float(p.dist)/PIXELS_PER_METER)
				inv_time=maxf(inv_time,float(p.get("inv",0)))
				if coeff>0: _burst(player.global_position,radius,coeff,c.stats)
			"proj","fan":
				_fan(origin,c.aim,int(p.get("k",1)),.18,coeff,radius if plan.kind=="proj" else 0.0,bool(p.get("pierce",0)),c.stats)
			"heal": _heal(p.pct)
			"shield": _set_shield(.3,p.dur)
			"zone": _zone(c.target if p.get("at",0) else origin,radius,coeff,p.dur,.4,bool(p.get("follow",0)),c.stats,"",bool(p.get("slow",0)))
	for f in plan.fx: _effect(f,c,c.power)
	if not echo:
		if plan.behavior=="echo": _schedule(.7,"echo",{"plan":plan})
		elif not plan.behavior.is_empty(): _effect(plan.behavior,c,c.power)
		if not plan.element.is_empty():
			for mob in _targets(c.target,110.0/PIXELS_PER_METER): _element(mob,plan.element,c.stats)

func damage_multiplier()->float:
	return 1.4 if buff_time>0 else 1.0
func attack_speed_multiplier()->float:
	return 1.3 if buff_time>0 else 1.0
func _heal(fraction:float)->void:
	player.health.heal(maxi(1,roundi(player.health.maximum*fraction)))
func _set_shield(fraction:float,duration:float)->void:
	shield=roundi(player.health.maximum*fraction)
	shield_time=duration

func _targets(center:Vector3,radius:float)->Array:
	var result:Array=[]
	for mob in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(mob) or not mob.health.alive(): continue
		var offset:Vector3=mob.global_position-center
		offset.y=0
		if offset.length()<=radius and _clear_area_path(center,mob.global_position): result.append(mob)
	result.sort_custom(func(a,b): return a.global_position.distance_squared_to(center)<b.global_position.distance_squared_to(center))
	return result
func _burst(center:Vector3,radius:float,coeff:float,stats:Dictionary,element:String="",slow:bool=false)->void:
	var count:=0
	for mob in _targets(center,radius):
		if _hit(mob,coeff,stats,element):
			count+=1
			if slow: mob.skill_slow=maxf(mob.skill_slow,2.5)
	player._report_strike(count)
	_flash(center,radius)
func _fan(origin:Vector3,aim:Vector3,count:int,step:float,coeff:float,radius:float,pierce:bool,stats:Dictionary)->void:
	for i in count:
		if _flights.size()>=MAX_FLIGHTS: break
		_launch(origin,aim.rotated(Vector3.UP,(i-(count-1)/2.0)*step),coeff,radius,pierce,stats)
func _ring(c:Dictionary,coeff:float)->void:
	for i in 8:
		if _flights.size()>=MAX_FLIGHTS: break
		_launch(player.global_position,Vector3.FORWARD.rotated(Vector3.UP,i*TAU/8),coeff,0,false,c.stats)
func _move_mob(mob,delta:Vector3)->void:
	# Collision-aware displacement; never move a boss or dead actor through geometry.
	if mob.health.alive() and not mob.boss: mob.move_and_collide(delta)
func _schedule(delay:float,kind:String,data:Dictionary)->void:
	if _jobs.size()<MAX_JOBS: _jobs.append({"due":_clock+delay,"kind":kind,"data":data})
func _effect(kind:String,c:Dictionary,power:float)->void:
	var s:Dictionary=c.stats
	var origin:Vector3=player.global_position
	var center:Vector3=c.target
	match kind:
		"heal": _heal(.12*minf(power,2))
		"ward": inv_time=maxf(inv_time,1+minf(power,2))
		"haste": buff_time=maxf(buff_time,4+power)
		"summon": _ally(origin,.7*power,12,150.0/PIXELS_PER_METER,1,false,s)
		"curse":
			for mob in _targets(center,120.0/PIXELS_PER_METER): mob.skill_mark=6
		"siphon":
			var hits:=0
			for mob in _targets(center,100.0/PIXELS_PER_METER):
				if _hit(mob,.9*power,s): hits+=1
			if hits>0: _heal(.025*hits)
		"knock":
			for mob in _targets(origin,130.0/PIXELS_PER_METER):
				var vector:Vector3=mob.global_position-origin
				vector.y=0
				_move_mob(mob,vector.normalized()*90/PIXELS_PER_METER)
				_hit(mob,.8*power,s)
		"pull":
			for mob in _targets(origin,200.0/PIXELS_PER_METER):
				var vector:Vector3=origin-mob.global_position
				vector.y=0
				_move_mob(mob,vector*.6)
		"zone": _zone(center,80.0/PIXELS_PER_METER,.9*power,4,.4,false,s)
		"chain":
			var seen:Array=[]
			for i in 4:
				var targets:=_targets(center,140.0/PIXELS_PER_METER)
				var selected=null
				for mob in targets:
					if not seen.has(mob): selected=mob; break
				if not is_instance_valid(selected): break
				seen.append(selected)
				center=selected.global_position
				_hit(selected,1.3*power,s)
				_flash(center,.45)
		"barrage": _fan(origin,c.aim,7,.12,power,0,false,s)
		"ring": _ring(c,1.4*power)
		"explosion": _burst(center,80.0/PIXELS_PER_METER,2.5*power,s)
		"meteor":
			_flash(center,70.0/PIXELS_PER_METER)
			_schedule(1,"burst",{"center":center,"radius":70.0/PIXELS_PER_METER,"coeff":4*power,"stats":s,"element":""})
		"blackhole": _schedule(1,"blackhole",{"center":center,"power":power,"stats":s})
		"blink":
			var delta:Vector3=center-origin
			delta.y=0
			if delta.length()>20.0/PIXELS_PER_METER: player.move_and_collide(delta.normalized()*(delta.length()-20.0/PIXELS_PER_METER))
			_burst(player.global_position,70.0/PIXELS_PER_METER,2*power,s)

func _special(kind:String,c:Dictionary,power:float,p:Dictionary)->void:
	var s:Dictionary=c.stats
	var origin:Vector3=player.global_position
	var center:Vector3=c.target
	var element:=str(p.get("el",""))
	if p.get("el") is float or p.get("el") is int: element=""
	if kind.begins_with("e_"):
		var ef:=kind.substr(2)
		_effect(ef,c,power if ef in ["barrage","summon"] else power*.5)
		if not element.is_empty():
			var mob=_nearest(origin,10)
			if is_instance_valid(mob): _element(mob,element,s)
		return
	match kind:
		"turret": _ally(origin,.9*power,12,260.0/PIXELS_PER_METER,.7,true,s)
		"beam":
			for mob in _targets(origin,320.0/PIXELS_PER_METER+1):
				var v:Vector3=mob.global_position-origin
				v.y=0
				var along:float=v.dot(c.aim)
				if along>0 and along<320.0/PIXELS_PER_METER and (v-c.aim*along).length()<.9:
					_hit(mob,3.5*power,s,element)
					_flash(mob.global_position,.35)
		"overload":
			var res:float=player.abilities.resource
			player.abilities.resource=0
			_burst(origin,120.0/PIXELS_PER_METER,(1+res/12)*power,s)
		"totem": _zone(origin,95.0/PIXELS_PER_METER,.6*power,10,.5,false,s,element,false,.03 if p.get("heal",0) else 0.0)
		"spiral":
			for i in 14: _schedule(i*.12,"projectile",{"aim":Vector3.FORWARD.rotated(Vector3.UP,i*.55),"coeff":1.1*power,"stats":s})
		"absorb":
			_set_shield(.35,6)
			_schedule(6,"burst",{"radius":110.0/PIXELS_PER_METER,"coeff":3*power,"stats":s,"element":""})
		"storm":
			for i in 10: _schedule(i*.5,"storm",{"power":power,"stats":s,"element":element})
		"pulse","blades":
			var count:=3 if kind=="pulse" else 8
			for i in count:
				_schedule(i*(.3 if kind=="pulse" else .2),"burst",{"radius":(60.0+i*35 if kind=="pulse" else 75.0)/PIXELS_PER_METER,"coeff":(.8 if kind=="pulse" else .45)*power,"stats":s,"element":element})
		"leap":
			var distance:=minf(260.0/PIXELS_PER_METER,origin.distance_to(center)) if center!=origin else 120.0/PIXELS_PER_METER
			for i in 6: _schedule((i+1)*.05,"move",{"delta":c.aim*distance/6.0})
			_schedule(.34,"leap_impact",{"stats":s,"power":power})
		"rain":
			for i in 14:
				var scattered:=center+Vector3(player.rng.randf_range(-120,120),0,player.rng.randf_range(-120,120))/PIXELS_PER_METER
				_schedule(i*.14,"burst",{"center":scattered,"radius":42.0/PIXELS_PER_METER,"coeff":.7*power,"stats":s,"element":element})
		"drain":
			for mob in _targets(origin,190.0/PIXELS_PER_METER).slice(0,5):
				_hit(mob,power,s,element)
				_heal(.04)
		"frostnova": _burst(origin,170.0/PIXELS_PER_METER,power,s,"ice")

func _job(job:Dictionary)->void:
	var d:Dictionary=job.data
	match job.kind:
		"echo": _execute(d.plan,true)
		"burst": _burst(d.get("center",player.global_position),d.radius,d.coeff,d.stats,d.element)
		"projectile":
			if _flights.size()<MAX_FLIGHTS: _launch(player.global_position,d.aim,d.coeff,0,false,d.stats)
		"move": player.move_and_collide(d.delta)
		"leap_impact":
			var center:Vector3=player.global_position
			_burst(center,100.0/PIXELS_PER_METER,1.8*d.power,d.stats)
			for mob in _targets(center,100.0/PIXELS_PER_METER):
				var offset:Vector3=mob.global_position-center
				offset.y=0
				_move_mob(mob,offset*.25)
		"storm":
			var candidates:=_targets(player.global_position,300.0/PIXELS_PER_METER)
			if not candidates.is_empty():
				var mob=candidates[player.rng.randi_range(0,candidates.size()-1)]
				_burst(mob.global_position,45.0/PIXELS_PER_METER,2.2*d.power,d.stats,d.element)
		"blackhole":
			for mob in _targets(d.center,150.0/PIXELS_PER_METER):
				var offset:Vector3=d.center-mob.global_position
				offset.y=0
				_move_mob(mob,offset*.8)
			_burst(d.center,90.0/PIXELS_PER_METER,3*d.power,d.stats)

func _element(mob,kind:String,stats:Dictionary)->void:
	if not is_instance_valid(mob) or not mob.health.alive(): return
	match kind:
		"ice": mob.skill_slow=3
		"shock":
			if mob.skill_stun<=0: mob.skill_stun=.9
		"void": mob.skill_mark=5
		"blood": _heal(.01)
		"fire","poison":
			var amount:Dictionary=player.combat_bridge.outgoing_coefficient(stats,.25 if kind=="fire" else .15,0.999999)
			if not amount.is_empty(): _dots[mob.get_instance_id()]={"actor":weakref(mob),"damage":amount.damage,"remaining":8 if kind=="fire" else 12,"next":_clock}

func _marker(center:Vector3,radius:float,color:Color,flat:bool=true)->MeshInstance3D:
	var mesh:=MeshInstance3D.new()
	if flat:
		var cylinder:=CylinderMesh.new()
		cylinder.top_radius=radius
		cylinder.bottom_radius=radius
		cylinder.height=.04
		mesh.mesh=cylinder
	else:
		var ball:=SphereMesh.new()
		ball.radius=radius
		ball.height=2*radius
		mesh.mesh=ball
	var material:=StandardMaterial3D.new()
	material.albedo_color=color
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override=material
	add_child(mesh)
	mesh.top_level=true
	mesh.global_position=center+Vector3(0,.08 if flat else .6,0)
	return mesh
func _zone(center:Vector3,radius:float,coeff:float,duration:float,interval:float,follow:bool,stats:Dictionary,element:String="",slow:bool=false,heal:float=0.0)->void:
	if _zones.size()>=MAX_ZONES: return
	var mesh:=_marker(center,radius,Color(0.35,0.65,0.84,.23))
	_zones.append({"mesh":mesh,"center":center,"radius":radius,"coeff":coeff,"expires":_clock+duration,"next":_clock,"interval":interval,"follow":follow,"stats":stats,"element":element,"slow":slow,"heal":heal})
func _ally(center:Vector3,coeff:float,duration:float,radius:float,interval:float,fixed:bool,stats:Dictionary)->void:
	if _allies.size()>=MAX_ALLIES: return
	var mesh:=_marker(center,.28,Color(0.68,0.87,0.98,.85),false)
	_allies.append({"mesh":mesh,"center":center,"coeff":coeff,"expires":_clock+duration,"next":_clock,"radius":radius,"interval":interval,"fixed":fixed,"stats":stats})

func _tick_effects(delta:float)->void:
	_clock+=delta
	buff_time=maxf(0,buff_time-delta)
	var due:Array[Dictionary]=[]
	var pending:Array[Dictionary]=[]
	for job in _jobs:
		if job.due<=_clock: due.append(job)
		else: pending.append(job)
	_jobs=pending
	for job in due: _job(job)
	for i in range(_zones.size()-1,-1,-1):
		var z:Dictionary=_zones[i]
		if z.follow: z.center=player.global_position
		z.mesh.global_position=z.center+Vector3(0,.08,0)
		while z.next<=_clock and z.next<z.expires:
			for mob in _targets(z.center,z.radius):
				if _hit(mob,z.coeff,z.stats,z.element) and z.slow: mob.skill_slow=maxf(mob.skill_slow,1)
			if z.heal>0 and player.global_position.distance_to(z.center)<z.radius: _heal(z.heal)
			z.next+=z.interval
		if _clock>=z.expires:
			z.mesh.queue_free()
			_zones.remove_at(i)
	for i in range(_allies.size()-1,-1,-1):
		var a:Dictionary=_allies[i]
		if not a.fixed:
			var offset:Vector3=player.global_position-a.center
			offset.y=0
			if offset.length()>45.0/PIXELS_PER_METER:
				var step:=offset.normalized()*minf(offset.length(),170.0/PIXELS_PER_METER*delta)
				if _clear_area_path(a.center,a.center+step): a.center+=step
		a.mesh.global_position=a.center+Vector3(0,.6,0)
		while a.next<=_clock and a.next<a.expires:
			var candidates:=_targets(a.center,a.radius)
			if not candidates.is_empty():
				_hit(candidates[0],a.coeff,a.stats)
				_flash(candidates[0].global_position,.3)
			a.next+=a.interval
		if _clock>=a.expires:
			a.mesh.queue_free()
			_allies.remove_at(i)
	for key in _dots.keys():
		var d:Dictionary=_dots[key]
		var mob=d.actor.get_ref()
		if is_instance_valid(mob):
			while mob.health.alive() and d.remaining>0 and d.next<=_clock:
				mob.receive_hit(d.damage)
				d.remaining-=1
				d.next+=.5
		if not is_instance_valid(mob) or not mob.health.alive() or d.remaining<=0: _dots.erase(key)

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

func _hit(mob,coefficient: float,stats: Dictionary,element:String="") -> bool:
	var q: Dictionary=player.combat_bridge.outgoing_coefficient(stats,coefficient*damage_multiplier(),float(player.rng.randi())/4294967296.0)
	if q.is_empty(): return false
	var ok: bool=mob.receive_hit(q.damage)
	if ok:
		player.last_combat_event="Crítico · %d"%q.damage if q.critical else "Habilidad · %d"%q.damage
		if not element.is_empty(): _element(mob,element,stats)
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
	if not is_finite(delta) or delta<0: return
	_tick_effects(delta)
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
	_jobs.clear()
	_dots.clear()
	for z in _zones:
		if is_instance_valid(z.mesh): z.mesh.queue_free()
	_zones.clear()
	for a in _allies:
		if is_instance_valid(a.mesh): a.mesh.queue_free()
	_allies.clear()
	buff_time=0
	for f in _flights:
		if is_instance_valid(f.mesh): f.mesh.queue_free()
	_flights.clear()
func reset() -> void:
	clear_flights()
	_cooldowns.clear()
	shield=0
	shield_time=0
	inv_time=0
