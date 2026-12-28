extends Node
## A's pilot adapters for source mechanics; unsupported variants never spend.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Specs=preload("res://scripts/skill_execution_core/execution_spec.gd")
const Recharge = preload("res://scripts/integration_c/c124_recharge.gd")
const Trajectory = preload("res://scripts/integration_c/c112_trajectory.gd")
const Combat = preload("res://scripts/combat.gd")
const Stage = preload("res://scripts/expeditions_c/skills/stage.gd")
const PIXELS_PER_METER := 32.0
const MAX_FLIGHTS := 64
const SUMMON_SECONDS := 12
const CURSE_SECONDS := 6
const SIPHON_HEAL := .025
const BUFF_DAMAGE := 1.4
const BUFF_SPEED := 1.3
const SUMMON_RANGE_PX := 150.0
const METEOR_RADIUS_PX := 70.0
const BLINK_RADIUS_PX := 70.0
const BEAM_HALF_WIDTH := .9
const FLIGHT_SECONDS := 1.2
const FLIGHT_SPEED_PX := 360.0
const CHAIN_RADIUS_PX := 140.0
const WELL_PULL_PX := 150.0
const WELL_DAMAGE_PX := 90.0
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
const MAX_SPECIAL_ACTORS:=256
const MAX_MOVING_EFFECTS:=12
var _orbitals:Array[Dictionary]=[]
var _boomerangs:Array[Dictionary]=[]
var _marks:Dictionary={}
var _infections:Dictionary={}
var _beacons:Dictionary={}
var _ultimate:Dictionary={}
var _channel:Dictionary={}
var _charges:Dictionary={}
var _charge_recharge:Dictionary={}

var _ink := Stage.new()

func _init() -> void:
	add_child(_ink)

func _paint() -> void:
	_ink.paint(player.global_position,shield>0,inv_time>0,buff_time>0,not _ultimate.is_empty())

static func supported(skill:Dictionary,rune:Dictionary={}) -> bool:
	return Specs.supports(skill,rune)

func configure(actor, authority) -> void:
	player=actor
	loadout=authority

func inspection(slot: int) -> Dictionary:
	if slot < 0 or slot >= 6 or loadout == null or player == null:
		return {"allowed":false, "reason":"invalid"}
	var state: Dictionary=loadout.snapshot()
	var id: String=state.slots[slot]
	var stats: Dictionary=player.stat_preview.get("effective",{})
	var remaining:float=_cooldowns.get(id,0.0)
	if _charge_recharge.has(id) and (slot>=2 or _charges.get(id,2)==0):
		remaining=maxf(remaining,_charge_recharge[id].left)
	var q: Dictionary=loadout.quote(slot,{"resource":player.abilities.resource,"cooldownRemaining":remaining,"costReduction":stats.get("resourceCost",0.0),"cooldownReduction":stats.get("cooldown",0.0)})
	q["remaining"]=remaining
	q["charges"]=_charges.get(id,2) if slot<2 else -1
	q["rechargeRemaining"]=_charge_recharge.get(id,{}).get("left",0.0)
	var beacon:Dictionary=_beacons.get(id,{})
	if not beacon.is_empty() and beacon.expires>_clock and beacon.rune==q.runeIndex and q.reason in ["cooldown","resource","ok"]:
		q.allowed=true
		q.reason="return"
		q.cost=0
		q["beaconRemaining"]=beacon.expires-_clock
	if not _channel.is_empty() and _channel.id==id:
		q.allowed=false
		q.reason="channel"
	if not supported(q.effectSpec.get("skill",{}),q.effectSpec.get("rune",{})):
		q.allowed=false
		if q.reason!="locked": q.reason="pending"
	return q

func cast(slot: int) -> bool:
	var trace=player.action_trace if "action_trace" in player else null
	var started:int=trace.begin() if trace!=null else -1
	var result:bool=_cast_impl(slot)
	if result: _paint()
	if started>=0:trace.end("skill_cast",started)
	return result

func _cast_impl(slot: int) -> bool:
	if slot<0 or slot>=6 or not player.active or player.inventory_open or player.attack_timer>0 or player.dodge_timer>0 or player.skill_timer>0: return false
	var q:=inspection(slot)
	if not q.allowed: return false
	if q.reason=="return":
		if not _return_beacon(q.skillId):
			player.last_combat_event="Retorno bloqueado"
			return false
		player.skill_timer=.35
		player.visual.cast_motion("recall",.35)
		return true
	var plan:=Specs.compose(q.skillId,q.runeIndex)
	if not _has_capacity(): return false
	if plan.kind=="heal" and plan.fx.is_empty() and plan.behavior.is_empty() and player.health.current==player.health.maximum: return false
	stop_channel()
	player.abilities.resource-=q.cost
	_cooldowns[q.skillId]=q.cooldownSeconds
	# Sequential recovery is tied to skill ID, not whichever slot currently holds it.
	if slot<2:
		var available:int=_charges.get(q.skillId,2)
		_charges[q.skillId]=available-1
		_charge_recharge[q.skillId]=Recharge.spend(_charge_recharge.get(q.skillId,{}),q.cooldownSeconds)
		_cooldowns[q.skillId]=minf(.35,q.cooldownSeconds) if available>1 else _charge_recharge[q.skillId].left
	player.skill_timer=.35
	var aimed:Dictionary=player.cursor_aim() if player.has_method("cursor_aim") else {}
	if not aimed.is_empty():player.heading=aimed.aim
	_execute(plan,false,aimed)
	if plan.legacyParams.get("ch",0) and _held("skill_%d"%(slot+1)):
		_channel={"look":_ink.style,"slot":slot,"id":q.skillId,"rune":q.runeIndex,"plan":plan,"cost":q.cost/3.0,"cooldown":q.cooldownSeconds,"next":_clock+.3}
	player.visual.cast_motion(plan.kind,.35,not _channel.is_empty())
	return true

func _has_capacity()->bool:
	return _jobs.size()<=MAX_JOBS-90 and _zones.size()<=MAX_ZONES-4 and _allies.size()<=MAX_ALLIES-4 and _flights.size()<=MAX_FLIGHTS-20 and _orbitals.size()<MAX_MOVING_EFFECTS and _boomerangs.size()<MAX_MOVING_EFFECTS

func stop_channel()->void:
	if _channel.is_empty(): return
	_cooldowns[_channel.id]=maxf(float(_cooldowns.get(_channel.id,0)),float(_channel.cooldown))
	_channel.clear()

func channeling()->bool: return not _channel.is_empty()

func _held(action: String) -> bool:
	return player.action_down(action) if player.has_method("action_down") else Input.is_action_pressed(action)

func _tick_channel()->void:
	if _channel.is_empty(): return
	var action:="skill_%d"%(_channel.slot+1)
	var state:Dictionary=loadout.snapshot()
	if not _held(action) or player.inventory_open or not player.active or player.dodge_timer>0 or Input.is_action_just_pressed("dodge") or state.slots[_channel.slot]!=_channel.id or state.runes.get(_channel.id,-1)!=_channel.rune:
		stop_channel()
		return
	while not _channel.is_empty() and _channel.next<=_clock:
		if player.abilities.resource<_channel.cost or not _has_capacity():
			stop_channel()
			break
		player.abilities.resource-=_channel.cost
		var plan:Dictionary=_channel.plan
		var p:Dictionary=plan.legacyParams
		var aimed:Dictionary=player.cursor_aim() if player.has_method("cursor_aim") else {}
		if not aimed.is_empty():player.heading=aimed.aim
		var c:=_context(plan.kind,aimed)
		_ink.style = _channel.look
		# A continuing whirlwind is one pulse; no stacked full-duration zones.
		if plan.kind=="zone": _burst(player.global_position,p.r/PIXELS_PER_METER,p.m,c.stats,str(plan.element),bool(p.get("slow",0)))
		else: _fan(c.origin,c.aim,int(p.get("k",1)),.18,p.m,plan.operations[0].params.legacyDistance/PIXELS_PER_METER,bool(p.get("pierce",0)),c.stats)
		if not plan.element.is_empty() and plan.kind!="zone":
			for mob in _targets(c.target,110.0/PIXELS_PER_METER): _element(mob,plan.element,c.stats)
		_channel.next+=.3
		player.skill_timer=maxf(player.skill_timer,.31)
		player.visual.cast_motion(plan.kind,.31,true)


func _context(kind:String,aimed:Dictionary={})->Dictionary:
	var origin:Vector3=player.global_position
	var aim:Vector3=player.heading
	var target:Vector3=origin
	if not aimed.is_empty():
		aim=aimed.aim
		target=aimed.target
	else:
		var nearest=_nearest(origin,10.0)
		if is_instance_valid(nearest):
			target=nearest.global_position
			aim=target-origin
			aim.y=0
			aim=aim.normalized() if aim.length_squared()>.00001 else player.heading
	var stats:Dictionary=player.stat_preview.effective.duplicate(true)
	var contextual:Dictionary=player.combat_stats_provider.call({"area":true} if kind not in ["proj","beam"] else {"singleTarget":true}) if player.combat_stats_provider.is_valid() else {}
	if not contextual.is_empty(): stats=contextual.effective.duplicate(true)
	var level:int=player.progression.snapshot().level
	return {"origin":origin,"target":target,"aim":aim,"stats":stats,"power":level_power(level)}

static func level_power(level: int) -> float:
	return 1.0+.6*log(1.0+level/30.0)/log(2.0)

func _execute(plan:Dictionary,echo:bool=false,aimed:Dictionary={})->void:
	var p:Dictionary=plan.legacyParams
	var c:=_context(plan.kind,aimed)
	var coeff:float=p.get("m",0.0)
	_ink.begin(plan,c,echo)
	var radius:float=plan.operations[0].params.get("legacyDistance",p.get("r",0.0))/PIXELS_PER_METER
	var origin:Vector3=c.origin
	if plan.skill.type=="buff" and not p.has("mx"):
		buff_time=maxf(buff_time,float(p.get("dur",0)))
		_ink.aura("buff")
	if p.has("mx"):
		if plan.kind=="recall":
			_set_beacon(plan,c,c.power*plan.powerScale)
		else: _special(plan.kind,c,c.power*plan.powerScale,p)
	else:
		match plan.kind:
			"aoe":
				var center:Vector3=c.target if p.get("at",0) else origin
				_burst(center,radius,coeff,c.stats,"",bool(p.get("slow",0)))
			"dash":
				player.move_and_collide(c.aim*float(p.dist)/PIXELS_PER_METER)
				_ink.link("path",origin,player.global_position,.38)
				inv_time=maxf(inv_time,float(p.get("inv",0)))
				if p.get("inv",0)>0: _ink.aura("ward")
				if coeff>0: _burst(player.global_position,radius,coeff,c.stats)
			"proj","fan":
				_fan(origin,c.aim,int(p.get("k",1)),.18,coeff,radius,bool(p.get("pierce",0)),c.stats)
			"heal":
				var info:Dictionary=plan.operations[0].params
				if info.get("adaptation","")=="heal_over_time_same_total":
					var total:int=maxi(1,roundi(player.health.maximum*p.pct))
					var ticks:int=info.ticks
					for i in ticks:
						var amount:int=floori(float(total)*(i+1)/ticks)-floori(float(total)*i/ticks)
						_schedule(float(info.durationMs)*(i+1)/(1000*ticks),"heal_tick",{"amount":amount})
				else: _heal(p.pct)
			"shield": _set_shield(.3,p.dur)
			"zone": _zone(c.target if p.get("at",0) else origin,radius,coeff,p.dur,.4,bool(p.get("follow",0)),c.stats,"",bool(p.get("slow",0)))
	for f in plan.fx: _effect(f,c,c.power)
	if not echo:
		if plan.behavior=="echo": _schedule(.7,"echo",{"plan":plan,"aimed":aimed.duplicate(true)})
		elif not plan.behavior.is_empty(): _effect(plan.behavior,c,c.power)
		if not plan.element.is_empty():
			for mob in _targets(c.target,110.0/PIXELS_PER_METER): _element(mob,plan.element,c.stats)

func damage_multiplier()->float:
	return (BUFF_DAMAGE if buff_time>0 else 1.0)*(1.0+float(_ultimate.get("damage",0)))
func attack_speed_multiplier()->float:
	return (BUFF_SPEED if buff_time>0 else 1.0)*(1.0+float(_ultimate.get("speed",0)))
func movement_multiplier()->float: return 1.0+float(_ultimate.get("move",0))
func defense_multiplier()->float: return 1.0-float(_ultimate.get("reduction",0))
func crit_bonus()->float: return float(_ultimate.get("crit",0))
func _ult_buff(duration:float,damage:float=0,speed:float=0,crit:float=0,move:float=0,reduction:float=0)->void:
	_ultimate={"left":duration,"damage":damage,"speed":speed,"crit":crit,"move":move,"reduction":reduction}
	_ink.aura("ultimate")
func _effective_stats(stats:Dictionary)->Dictionary:
	if crit_bonus()<=0: return stats
	var result:=stats.duplicate(true)
	result.critExtra=minf(2.0,float(result.get("critExtra",0))+crit_bonus())
	return result
func _heal(fraction:float)->void:
	if player.health.heal(maxi(1,roundi(player.health.maximum*fraction))):
		_ink.pulse("restore",player.global_position+Vector3.UP*.65,.44,.45)
func _set_shield(fraction:float,duration:float)->void:
	shield=roundi(player.health.maximum*fraction)
	shield_time=duration
	_ink.aura("shield")

func _targets(center:Vector3,radius:float)->Array:
	var result:Array=[]
	for mob in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(mob) or not mob.health.alive(): continue
		var offset:Vector3=mob.global_position-center
		offset.y=0
		if offset.length()<=radius and _clear_area_path(center,mob.global_position): result.append(mob)
	result.sort_custom(func(a,b): return a.global_position.distance_squared_to(center)<b.global_position.distance_squared_to(center))
	return result
func _burst(center:Vector3,radius:float,coeff:float,stats:Dictionary,element:String="",slow:bool=false,report:bool=true,art:String="burst")->void:
	var count:=0
	for mob in _targets(center,radius):
		if _hit(mob,coeff,stats,element):
			count+=1
			if slow:
				mob.skill_slow=maxf(mob.skill_slow,2.5)
				_ink.track_status(mob)
	if report: player._report_strike(count)
	_ink.pulse(art,center,radius,.49)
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
	if mob.health.alive() and not mob.boss:
		var before: Vector3 = mob.global_position
		mob.move_and_collide(delta)
		_ink.link("displace",before,mob.global_position,.29)
func _schedule(delay:float,kind:String,data:Dictionary)->void:
	if _jobs.size()<MAX_JOBS: _jobs.append({"due":_clock+delay,"kind":kind,"data":data,"look":_ink.style})
func _effect(kind:String,c:Dictionary,power:float)->void:
	var s:Dictionary=c.stats
	var origin:Vector3=player.global_position
	var center:Vector3=c.target
	if kind in ["heal","haste","ward","knock","pull"]:
		var reach := 200.0/PIXELS_PER_METER if kind=="pull" else (130.0/PIXELS_PER_METER if kind=="knock" else 1.04)
		_ink.pulse(kind,origin,reach,.42)
		if kind=="ward": _ink.aura("ward")
		if kind=="haste": _ink.aura("buff")
	match kind:
		"heal": _heal(.12*minf(power,2))
		"ward": inv_time=maxf(inv_time,1+minf(power,2))
		"haste": buff_time=maxf(buff_time,4+power)
		"summon": _ally(origin,.7*power,SUMMON_SECONDS,SUMMON_RANGE_PX/PIXELS_PER_METER,1,false,s)
		"curse":
			_ink.pulse("curse",center,120.0/PIXELS_PER_METER,.54)
			for mob in _targets(center,120.0/PIXELS_PER_METER):
				mob.skill_mark=CURSE_SECONDS
				_ink.track_status(mob)
		"siphon":
			var hits:=0
			for mob in _targets(center,100.0/PIXELS_PER_METER):
				if _hit(mob,.9*power,s):
					hits+=1
					_ink.link("drain",mob.global_position,origin,.44)
			if hits>0: _heal(SIPHON_HEAL*hits)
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
			var source := origin
			for i in 4:
				var targets:=_targets(center,CHAIN_RADIUS_PX/PIXELS_PER_METER)
				var selected=null
				for mob in targets:
					if not seen.has(mob): selected=mob; break
				if not is_instance_valid(selected): break
				seen.append(selected)
				center=selected.global_position
				_hit(selected,1.3*power,s)
				_ink.link("chain",source,center,.26+i*.055)
				source = center
		"barrage": _fan(origin,c.aim,7,.12,power,0,false,s)
		"ring": _ring(c,1.4*power)
		"explosion": _burst(center,80.0/PIXELS_PER_METER,2.5*power,s,"",false,true,"explosion")
		"meteor":
			_ink.pulse("meteor",center,METEOR_RADIUS_PX/PIXELS_PER_METER,1.0)
			_schedule(1,"burst",{"center":center,"radius":METEOR_RADIUS_PX/PIXELS_PER_METER,"coeff":4*power,"stats":s,"element":""})
		"blackhole":
			_ink.pulse("well",center,WELL_PULL_PX/PIXELS_PER_METER,1.0)
			_schedule(1,"blackhole",{"center":center,"power":power,"stats":s})
		"blink":
			var delta:Vector3=center-origin
			delta.y=0
			if delta.length()>20.0/PIXELS_PER_METER: player.move_and_collide(delta.normalized()*(delta.length()-20.0/PIXELS_PER_METER))
			_ink.link("blink",origin,player.global_position,.46)
			_burst(player.global_position,BLINK_RADIUS_PX/PIXELS_PER_METER,2*power,s)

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
		"orbit": _add_orbit(origin,int(p.get("o3",3)),.6*power,s,element)
		"mark":
			var mob=_nearest(origin,10)
			if is_instance_valid(mob): _add_mark(mob,6*power,s,element)
		"boomer":
			if _boomerangs.size()<MAX_MOVING_EFFECTS:
				_boomerangs.append({"mesh":_marker(origin,"boomer",.16,.6,c.aim),"center":origin,"aim":c.aim,"elapsed":0.0,"out":{},"back":{},"coeff":2*power,"stats":s,"element":element})
		"charge":
			for i in 8: _schedule((i+1)*.04,"charge_step",{"aim":c.aim,"power":power,"stats":s})
		"contagio":
			for mob in _targets(origin,160.0/PIXELS_PER_METER): _infect(mob,s)
		"ult_titan":
			_ult_buff(10,1,.5)
			_special("pulse",c,power*2.5,{})
		"ult_deadly":
			_ult_buff(8,.2,0,.4)
			for i in 30: _schedule(i*.1,"deadly",{"power":power,"stats":s})
		"ult_cata":
			for i in 5: _schedule(i*.6,"cataclysm",{"power":power,"stats":s})
			_special("frostnova",c,power*2,{})
		"ult_holy":
			_heal(.4)
			_set_shield(.5,10)
			_ult_buff(10,.5,0,0,0,.15)
			_special("pulse",c,power*2,{})
		"ult_shadow":
			_ult_buff(10,0,.5,0,.4)
			for i in 40: _schedule(i*.25,"burst",{"radius":75.0/PIXELS_PER_METER,"coeff":.8*power,"stats":s,"element":element})
		"ult_plague":
			_burst(origin,320.0/PIXELS_PER_METER,6*power,s,"poison")
			_heal(.25)
			_effect("summon",c,power*.5)
		"ult_thousand":
			_ult_buff(12,.5,1)
			_special("blades",c,power*2.5,{})
		"turret": _ally(origin,.9*power,12,260.0/PIXELS_PER_METER,.7,true,s)
		"beam":
			# Clip the visual line against world geometry only. Damage still
			# uses the original per-enemy tests below, including beam width.
			var beam_end: Vector3 = origin+c.aim*(320.0/PIXELS_PER_METER)
			var ray := PhysicsRayQueryParameters3D.create(origin+Vector3.UP*.77,beam_end+Vector3.UP*.77,1)
			var wall: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(ray)
			if not wall.is_empty(): beam_end=wall.position-Vector3.UP*.77
			_ink.link("beam",origin,beam_end,.38)
			for mob in _targets(origin,320.0/PIXELS_PER_METER+1):
				var v:Vector3=mob.global_position-origin
				v.y=0
				var along:float=v.dot(c.aim)
				if along>0 and along<320.0/PIXELS_PER_METER and (v-c.aim*along).length()<BEAM_HALF_WIDTH:
					_hit(mob,3.5*power,s,element)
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
				_ink.link("drain",mob.global_position,origin,.52)
				_heal(.04)
		"frostnova": _burst(origin,170.0/PIXELS_PER_METER,power,s,"ice")

func _job(job:Dictionary)->void:
	var d:Dictionary=job.data
	match job.kind:
		"heal_tick":
			if player.health.heal(d.amount):
				_ink.pulse("restore",player.global_position+Vector3.UP*.65,.44,.37)
		"charge_step":
			var previous: Vector3 = player.global_position
			player.move_and_collide(d.aim*24.0/PIXELS_PER_METER)
			_ink.link("path",previous,player.global_position,.24)
			for mob in _targets(player.global_position,40.0/PIXELS_PER_METER):
				_hit(mob,1.1*d.power,d.stats)
				_move_mob(mob,d.aim*14.0/PIXELS_PER_METER)
		"deadly","cataclysm":
			var mob=_nearest(player.global_position,10)
			var center:Vector3=mob.global_position if is_instance_valid(mob) else player.global_position
			var scatter:float=150.0 if job.kind=="deadly" else 110.0
			center+=Vector3(player.rng.randf_range(-scatter,scatter),0,player.rng.randf_range(-scatter,scatter))/PIXELS_PER_METER
			if job.kind=="deadly":
				_ink.pulse("strike",center,.5,.21)
				_burst(center,46.0/PIXELS_PER_METER,1.2*d.power,d.stats,"",false,false)
			else:
				_ink.pulse("meteor",center,METEOR_RADIUS_PX/PIXELS_PER_METER,1.0)
				_schedule(1,"burst",{"center":center,"radius":METEOR_RADIUS_PX/PIXELS_PER_METER,"coeff":3.6*d.power,"stats":d.stats,"element":"fire"})
		"echo":
			var aimed:Dictionary=d.get("aimed",{})
			if not aimed.is_empty():
				var delta:Vector3=aimed.target-player.global_position
				delta.y=0
				var center:Vector3=player.global_position+delta.limit_length(10.0)
				if not _clear_area_path(player.global_position,center):center=player.global_position
				aimed={"aim":aimed.aim,"target":center}
			_execute(d.plan,true,aimed)
		"burst":
			if _ink.style.get("kind")=="rain":
				_ink.pulse("strike",d.center,.45,.24)
			_burst(d.get("center",player.global_position),d.radius,d.coeff,d.stats,d.element,false,false)
		"projectile":
			if _flights.size()<MAX_FLIGHTS: _launch(player.global_position,d.aim,d.coeff,0,false,d.stats)
		"move":
			var previous: Vector3 = player.global_position
			player.move_and_collide(d.delta)
			_ink.link("jump",previous,player.global_position,.29)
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
				_ink.pulse("lightning",mob.global_position,.4,.24)
				_burst(mob.global_position,45.0/PIXELS_PER_METER,2.2*d.power,d.stats,d.element)
		"blackhole":
			for mob in _targets(d.center,WELL_PULL_PX/PIXELS_PER_METER):
				var offset:Vector3=d.center-mob.global_position
				offset.y=0
				_move_mob(mob,offset*.8)
			_burst(d.center,WELL_DAMAGE_PX/PIXELS_PER_METER,3*d.power,d.stats)

func _element(mob,kind:String,stats:Dictionary)->void:
	if not is_instance_valid(mob) or not mob.health.alive(): return
	match kind:
		"ice": mob.skill_slow=3
		"shock":
			if mob.skill_stun<=0: mob.skill_stun=.9
		"void": mob.skill_mark=5
		"blood":
			_heal(.01)
			_ink.link("drain",mob.global_position,player.global_position,.23)
		"fire","poison":
			var amount:Dictionary=player.combat_bridge.outgoing_coefficient(stats,.25 if kind=="fire" else .15,0.999999)
			if not amount.is_empty(): _dots[mob.get_instance_id()]={"look":_ink.style,"element":kind,"actor":weakref(mob),"damage":amount.damage,"remaining":8 if kind=="fire" else 12,"next":_clock}
	if kind in ["ice","shock","void"]: _ink.track_status(mob)

# Logical anchors keep the old simulation positions. Only the presentation
# stage owns geometry. No transforms from a trail feed back into ray tests.
func _marker(center: Vector3, role: String, radius: float, height: float, direction: Vector3 = Vector3.FORWARD, duration: float = 0.0) -> Node3D:
	var anchor:=Node3D.new()
	add_child(anchor)
	anchor.top_level=true
	anchor.global_position=center+Vector3.UP*height
	_ink.bind_anchor(anchor,role,radius,direction,duration)
	return anchor

func _zone(center:Vector3,radius:float,coeff:float,duration:float,interval:float,follow:bool,stats:Dictionary,element:String="",slow:bool=false,heal:float=0.0)->void:
	if _zones.size()>=MAX_ZONES: return
	var mesh:=_marker(center,"zone",radius,.08)
	_zones.append({"mesh":mesh,"center":center,"radius":radius,"coeff":coeff,"expires":_clock+duration,"next":_clock,"interval":interval,"follow":follow,"stats":stats,"element":element,"slow":slow,"heal":heal})
func _ally(center:Vector3,coeff:float,duration:float,radius:float,interval:float,fixed:bool,stats:Dictionary)->void:
	if _allies.size()>=MAX_ALLIES: return
	var mesh:=_marker(center,"turret" if fixed else "ally",.28,.6)
	_allies.append({"mesh":mesh,"center":center,"coeff":coeff,"expires":_clock+duration,"next":_clock,"radius":radius,"interval":interval,"fixed":fixed,"stats":stats})

func _tick_effects(delta:float)->void:
	_clock+=delta
	_ink.time=_clock
	buff_time=maxf(0,buff_time-delta)
	if not _ultimate.is_empty():
		_ultimate.left-=delta
		if _ultimate.left<=0: _ultimate.clear()
	_tick_advanced(delta)
	_tick_channel()
	var due:Array[Dictionary]=[]
	var pending:Array[Dictionary]=[]
	for job in _jobs:
		if job.due<=_clock: due.append(job)
		else: pending.append(job)
	_jobs=pending
	for job in due:
		_ink.style=job.look
		_job(job)
	for i in range(_zones.size()-1,-1,-1):
		var z:Dictionary=_zones[i]
		_ink.resume_anchor(z.mesh)
		if z.follow: z.center=player.global_position
		z.mesh.global_position=z.center+Vector3(0,.08,0)
		while z.next<=_clock and z.next<z.expires:
			for mob in _targets(z.center,z.radius):
				if _hit(mob,z.coeff,z.stats,z.element) and z.slow:
					mob.skill_slow=maxf(mob.skill_slow,1)
					_ink.track_status(mob)
			if z.heal>0 and player.global_position.distance_to(z.center)<z.radius: _heal(z.heal)
			z.next+=z.interval
		if _clock>=z.expires:
			z.mesh.queue_free()
			_zones.remove_at(i)
	for i in range(_allies.size()-1,-1,-1):
		var a:Dictionary=_allies[i]
		_ink.resume_anchor(a.mesh)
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
				_ink.link("bolt",a.center+a.mesh.get_meta(&"cast_offset",Vector3.ZERO),candidates[0].global_position,.23)
			a.next+=a.interval
		if _clock>=a.expires:
			a.mesh.queue_free()
			_allies.remove_at(i)
	for key in _dots.keys():
		var d:Dictionary=_dots[key]
		var mob=d.actor.get_ref()
		if is_instance_valid(mob):
			while mob.health.alive() and d.remaining>0 and d.next<=_clock:
				if mob.receive_hit(d.damage):
					_ink.style=d.look
					_ink.pulse(d.element,mob.global_position+Vector3.UP,.36,.24)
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
	var q: Dictionary=player.combat_bridge.outgoing_coefficient(_effective_stats(stats),coefficient*damage_multiplier(),float(player.rng.randi())/4294967296.0)
	if q.is_empty(): return false
	var before:int=mob.health.current
	var ok: bool=mob.receive_hit(q.damage)
	if ok:
		player.last_combat_event="Escudo absorbió el impacto" if before==mob.health.current else ("Crítico · %d"%(before-mob.health.current) if q.critical else "Habilidad · %d"%(before-mob.health.current))
		player.presentation_event.emit("critical" if q.critical else "impact",mob.global_position,player.heading)
		_ink.pulse("blocked" if before==mob.health.current else ("critical" if q.critical else "hit"),mob.global_position+Vector3.UP*.68,.89 if q.critical else .55,.26)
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
			if slow:
				mob.skill_slow=maxf(mob.skill_slow,2.5)
				_ink.track_status(mob)
	return count
func _clear_area_path(origin:Vector3,target:Vector3)->bool:
	origin.y=.5
	target.y=.5
	if origin.distance_squared_to(target)<.00001: return true
	var query:=PhysicsRayQueryParameters3D.create(origin,target,1)
	return player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
func _launch(origin:Vector3,direction:Vector3,coeff:float,radius:float,pierce:bool,stats:Dictionary) -> void:
	var mesh:=_marker(origin,"flight",.11,.6,direction)
	_flights.append({"mesh":mesh,"direction":direction,"coeff":coeff,"radius":radius,"pierce":pierce,"stats":stats,"life":FLIGHT_SECONDS,"excluded":Array([],TYPE_RID,"",null)})
	player.presentation_event.emit("projectile",origin,direction)
func tick(delta:float) -> void:
	if not is_finite(delta) or delta<0 or not player.active or player.inventory_open or get_tree().paused: return
	# Process deadlines in chronological order even when a frame is unusually long.
	# Bound pathological externally supplied deltas; normal physics frames are <.1 s.
	var left:=minf(delta,30.0)
	while left>0.000001 and player.active:
		var step:=minf(left,.1)
		_tick_slice(step)
		left-=step
	_paint()

func _tick_slice(delta:float)->void:
	for id in _charge_recharge.keys():
		var recharge:Dictionary=_charge_recharge[id]
		recharge.left-=delta
		while recharge.left<=0 and _charges[id]<2:
			_charges[id]+=1
			recharge.left+=recharge.duration
		if _charges[id]>=2: _charge_recharge.erase(id)
	_tick_effects(delta)
	for key in _cooldowns.keys():
		_cooldowns[key]=maxf(0,_cooldowns[key]-delta)
		if _cooldowns[key]<=0: _cooldowns.erase(key)
	shield_time=maxf(0,shield_time-delta)
	if shield_time==0: shield=0
	inv_time=maxf(0,inv_time-delta)
	for i in range(_flights.size()-1,-1,-1):
		var f:Dictionary=_flights[i]
		_ink.resume_anchor(f.mesh)
		var from:Vector3=f.mesh.global_position
		var to:Vector3=from+f.direction*(FLIGHT_SPEED_PX/PIXELS_PER_METER)*minf(delta,f.life)
		var expired:=false
		var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
		for impact in Trajectory.sweep(space, from, to, f.pierce, f.excluded):
			var mob=impact.collider
			if is_instance_valid(mob) and mob.is_in_group("enemies") and mob.health.alive():
				if f.pierce:
					_hit(mob,f.coeff,f.stats)
				else:
					if f.radius>0:
						_area(impact.position,f.radius,f.coeff,f.stats,false)
						_ink.pulse("burst",impact.position-Vector3.UP*.6,f.radius,.43)
					else: _hit(mob,f.coeff,f.stats)
					expired=true
			else:
				_ink.pulse("wall",impact.position,.34,.17)
				expired=true
			if expired:
				to = impact.position
				break
		f.mesh.global_position=to
		f.life-=delta
		if expired or f.life<=0:
			f.mesh.queue_free()
			_flights.remove_at(i)
func absorb(amount:int)->int:
	var absorbed:=mini(shield,maxi(0,amount))
	shield-=absorbed
	if absorbed>0: _ink.shield_contact(player.global_position,shield==0)
	return amount-absorbed
func clear_flights() -> void:
	_ink.clear()
	stop_channel()
	_clear_advanced()
	shield=0
	shield_time=0
	inv_time=0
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
	_charges.clear()
	_charge_recharge.clear()
	shield=0
	shield_time=0
	inv_time=0

# Special effects exist only in the current expedition. Actors are weak references:
# a removed scene can never be resurrected by a pending damage operation.
func _add_orbit(origin:Vector3,count:int,coeff:float,stats:Dictionary,element:String)->void:
	if _orbitals.size()>=MAX_MOVING_EFFECTS: return
	var meshes:Array[Node3D]=[]
	for i in clampi(count,1,8): meshes.append(_marker(origin,"orbit",.18,.6))
	_orbitals.append({"meshes":meshes,"age":0.0,"coeff":coeff,"stats":stats,"element":element,"hits":{}})

func _add_mark(mob,coeff:float,stats:Dictionary,element:String)->void:
	var key:int=mob.get_instance_id()
	if not _marks.has(key) and _marks.size()>=MAX_SPECIAL_ACTORS: return
	if _marks.has(key): _marks[key].mesh.queue_free()
	_marks[key]={"actor":weakref(mob),"mesh":_marker(mob.global_position,"mark",.36,1.9,Vector3.FORWARD,3.0),"expires":_clock+3.0,"coeff":coeff,"stats":stats,"element":element}

func _infect(mob,stats:Dictionary)->void:
	var key:int=mob.get_instance_id()
	if _infections.has(key) or _infections.size()>=MAX_SPECIAL_ACTORS: return
	_infections[key]={"actor":weakref(mob),"mesh":_marker(mob.global_position,"infection",.22,1.45),"stats":stats}

func _set_beacon(plan:Dictionary,c:Dictionary,power:float)->void:
	if _beacons.has(plan.id): _beacons[plan.id].mesh.queue_free()
	_beacons[plan.id]={"point":c.origin,"mesh":_marker(c.origin,"beacon",.55,.08),"expires":_clock+8,"power":power,"stats":c.stats,"rune":int(plan.rune.get("index",-1))}

func _return_beacon(id:String)->bool:
	var b:Dictionary=_beacons.get(id,{})
	if b.is_empty() or b.expires<=_clock: return false
	var origin:Vector3=player.global_position
	var delta:Vector3=b.point-origin
	# Test the actor's collision volume, not just a ray. No crossing a wall.
	if not _clear_area_path(origin,b.point) or player.test_move(player.global_transform,delta): return false
	_beacons.erase(id)
	_ink.resume_anchor(b.mesh)
	b.mesh.queue_free()
	player.move_and_collide(delta)
	_burst(origin,70.0/PIXELS_PER_METER,2*b.power,b.stats)
	_ink.link("blink",origin,player.global_position,.39)
	_burst(player.global_position,70.0/PIXELS_PER_METER,2*b.power,b.stats)
	return true

func _tick_advanced(delta:float)->void:
	for key in _beacons.keys():
		if _beacons[key].expires<=_clock:
			_beacons[key].mesh.queue_free()
			_beacons.erase(key)
	for key in _marks.keys():
		var m:Dictionary=_marks[key]
		_ink.resume_anchor(m.mesh)
		var mob=m.actor.get_ref()
		if not is_instance_valid(mob):
			m.mesh.queue_free()
			_marks.erase(key)
			continue
		m.mesh.global_position=mob.global_position+Vector3(0,1.9,0)
		if not mob.health.alive() or _clock>=m.expires:
			# Erase before damage; a detonation cannot trigger itself twice.
			_marks.erase(key)
			m.mesh.queue_free()
			_burst(mob.global_position,90.0/PIXELS_PER_METER,m.coeff,m.stats,m.element)
	for key in _infections.keys():
		var infection:Dictionary=_infections[key]
		_ink.resume_anchor(infection.mesh)
		var mob=infection.actor.get_ref()
		if not is_instance_valid(mob):
			infection.mesh.queue_free()
			_infections.erase(key)
			continue
		infection.mesh.global_position=mob.global_position+Vector3(0,1.45,0)
		if not mob.health.alive():
			_infections.erase(key)
			infection.mesh.queue_free()
			for other in _targets(mob.global_position,150.0/PIXELS_PER_METER):
				if not _infections.has(other.get_instance_id()):
					_infect(other,infection.stats)
					_ink.link("spread",mob.global_position,other.global_position,.35)
					_element(other,"poison",infection.stats)
	# Substep moving effects to avoid skipping contact on a long simulation frame.
	for index in range(_orbitals.size()-1,-1,-1):
		var orbit:Dictionary=_orbitals[index]
		_ink.resume_anchor(orbit.meshes[0])
		var remaining:float=minf(delta,6.0-orbit.age)
		while remaining>0.00001:
			var step:=minf(.05,remaining)
			orbit.age+=step
			remaining-=step
			for i in orbit.meshes.size():
				var angle:float=orbit.age*4+float(i)*TAU/orbit.meshes.size()
				var point:Vector3=player.global_position+Vector3(cos(angle),0,sin(angle))*55.0/PIXELS_PER_METER
				orbit.meshes[i].global_position=point+Vector3(0,.65,0)
				if not _clear_area_path(player.global_position,point): continue
				for mob in _targets(point,.85):
					var id:int=mob.get_instance_id()
					if float(orbit.hits.get(id,-1))<=orbit.age:
						orbit.hits[id]=orbit.age+.45
						_hit(mob,orbit.coeff,orbit.stats,orbit.element)
		if orbit.age>=5.99999:
			for mesh in orbit.meshes: mesh.queue_free()
			_orbitals.remove_at(index)
	for index in range(_boomerangs.size()-1,-1,-1):
		var b:Dictionary=_boomerangs[index]
		_ink.resume_anchor(b.mesh)
		var remaining:float=minf(delta,.9-b.elapsed)
		var blocked:=false
		while remaining>0.00001:
			var returning:bool=b.elapsed>=.39999
			var step:=minf(.025,remaining)
			if not returning: step=minf(step,.4-b.elapsed)
			var aim:Vector3=b.aim if not returning else (player.global_position-b.center)
			aim.y=0
			var travel:float=340.0/PIXELS_PER_METER*step
			if returning: travel=minf(travel,aim.length())
			var point:Vector3=b.center+aim.normalized()*travel
			if not _clear_area_path(b.center,point):
				blocked=true
				break
			b.center=point
			b.elapsed+=step
			remaining-=step
			var hits:Dictionary=b.back if returning else b.out
			for mob in _targets(point,.85):
				var id:int=mob.get_instance_id()
				if not hits.has(id):
					hits[id]=true
					_hit(mob,b.coeff,b.stats,b.element)
			b.mesh.global_position=point+Vector3(0,.65,0)
			if returning and travel<.001:
				blocked=true
				break
		if blocked or b.elapsed>=.89999:
			b.mesh.queue_free()
			_boomerangs.remove_at(index)

func _clear_advanced()->void:
	for orbit in _orbitals:
		for mesh in orbit.meshes:
			if is_instance_valid(mesh): mesh.queue_free()
	for b in _boomerangs:
		if is_instance_valid(b.mesh): b.mesh.queue_free()
	for ledger in [_marks,_infections,_beacons]:
		for record in ledger.values():
			if is_instance_valid(record.mesh): record.mesh.queue_free()
		ledger.clear()
	_orbitals.clear()
	_boomerangs.clear()
	_ultimate.clear()
