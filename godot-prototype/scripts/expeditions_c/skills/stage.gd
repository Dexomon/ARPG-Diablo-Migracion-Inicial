extends "res://scripts/expeditions_c/skills/motions.gd"
## Owned by one SkillRuntime, advanced on its simulation clock. Effects carry
## the look of the cast that created them, never a lookup of the current slot.
const Score = preload("res://scripts/expeditions_c/skills/score.gd")
const MAX_PULSES := 56
const MAX_SPARKS := 20
const MAX_STATUS := 24
var style := {}
var time := 0.0
var _moving: Array[Dictionary] = []
var _lasting: Array[Dictionary] = []
var _pulses: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _auras := {}
var _status := {}
var _summons := 0

func begin(plan: Dictionary, context: Dictionary, echo: bool = false) -> void:
	style = Score.compose(plan,context.aim)
	_summons = 0
	if style.is_empty(): return
	pulse("echo" if echo else "cast",context.origin,.85,.48)
	if plan.kind in ["heal","buff","shield","absorb"] or plan.kind.begins_with("ult_"):
		pulse("burst",context.origin,1.36,.72)

func pulse(kind: String, at: Vector3, radius: float, lifetime: float, end: Vector3 = Vector3.ZERO, source: Dictionary = {}) -> void:
	var look := style if source.is_empty() else source
	if look.is_empty(): return
	var small := kind in ["hit","critical","blocked","fire","poison","wall","restore","displace"]
	var events := _sparks if small else _pulses
	if events.size()>=(MAX_SPARKS if small else MAX_PULSES):
		events.pop_front()
	events.append({"kind":kind,"at":at,"end":end,"radius":maxf(.14,radius),"life":lifetime,"start":time,"look":look})

func shield_contact(at: Vector3, broken: bool) -> void:
	if _auras.has("shield"):
		pulse("break" if broken else "guard",at,.89,.33,Vector3.ZERO,_auras.shield)

func link(kind: String, a: Vector3, b: Vector3, lifetime: float = .28) -> void:
	if a.distance_squared_to(b)>.0001:
		pulse(kind,a,.32,lifetime,b)

func aura(kind: String) -> void:
	if not style.is_empty(): _auras[kind]=style

func bind_anchor(node: Node3D, role: String, radius: float, direction: Vector3, duration: float) -> void:
	node.set_meta(&"cast_art",style)
	var trace := {"node":weakref(node),"kind":role,"radius":radius,"look":style,"start":time,
		"heading":direction,"life":duration,"tail":PackedVector3Array(),"offset":Vector3.ZERO}
	if role=="ally":
		if _summons>0: trace.offset=Vector3(.86 if _summons%2 else -.86,0,.32)
		_summons+=1
		node.set_meta(&"cast_offset",trace.offset)
	if role in ["flight","boomer","orbit"]: _moving.append(trace)
	else: _lasting.append(trace)

func resume_anchor(node: Node3D) -> void:
	style=node.get_meta(&"cast_art",{})

func clear() -> void:
	style={}
	_moving.clear()
	_lasting.clear()
	_pulses.clear()
	_sparks.clear()
	_auras.clear()
	_status.clear()
	used=0
	finish_frame()

func _tint(look: Dictionary, alpha: float) -> void:
	ink=look.ink
	light=look.light
	opacity=alpha

func _anchor(trace: Dictionary) -> void:
	var node: Node3D = trace.node.get_ref()
	var look: Dictionary = trace.look
	var at: Vector3 = node.global_position + trace.offset
	var age: float = time-trace.start
	var r: float = trace.radius
	var spin := age*2.8
	_tint(look,1.0)
	match trace.kind:
		"flight","orbit","boomer":
			trail(trace,at,look,age)
		"zone":
			# Broken boundary, animated interior, distinguish stationary traps
			# from the player's moving consecration or whirlwind.
			var wave := fmod(age,1.18)/1.18
			opacity=.47
			for i in 4: arc(at,r,i*PI*.5+age*.23,1.28,.042,0,7)
			opacity=.52+.15*sin(age*6)
			bloom(look,at,r*.94,wave,look.form)
			if look.kind=="totem":
				stroke(at,at+UP*1.73,.19,ink)
				seal(at+UP*1.63,.55,look)
			elif look.form=="snare":
				figure(look.figure,at+UP*.23,radial(spin),.46,age)
			elif look.form=="wheel":
				for i in 3:
					var v := radial(spin+TAU*i/3)
					figure(look.figure,at+UP*.53+v*r*.72,v.cross(UP),.39,age)
		"ally","turret":
			companion(at,look,age,trace.kind=="turret")
		"beacon":
			for i in 2: arc(at,r,spin+i*PI,2.45,.075,.44)
			seal(at+UP*(.91+.1*sin(spin)),.47,look)
		"mark","infection":
			if trace.kind=="infection":
				for i in 3:
					gem(at+radial(spin+i*TAU/3)*.19,.098,light if i==0 else ink)
			else:
				var left := 1.0-clampf(age/trace.life,0,1)
				seal(at,.33+.07*sin(age*9),look)
				if left>0:
					stroke(at-view_x*.4+view_y*.46,at+view_x*(left*.8-.4)+view_y*.46,.04,ink)

func _pulse(event: Dictionary) -> void:
	var t: float = clampf((time-event.start)/event.life,0,1)
	var at: Vector3 = event.at
	var end: Vector3 = event.end
	var r: float = event.radius
	var look: Dictionary = event.look
	var aim: Vector3 = look.aim
	var side := aim.cross(UP)
	var spin := TAU*t
	_tint(look,1.0-t*t)
	match event.kind:
		"cast","echo":
			var height := 1.63+.65*t
			var aura_pos := at+UP*height
			seal(aura_pos,(.42+.24*sin(PI*t))*(1.22 if event.kind=="echo" else 1.0),look,minf(1,t*5+.2))
			for j in 2:
				arc(at+UP*.23,.49+.21*t,spin*.5+PI*j,1.78,.055,.48+t*.55)
			if look.kind in ["beam","proj","fan","e_barrage","e_ring","spiral","boomer","drain","e_chain","storm","e_blackhole","e_meteor","rain","turret","e_summon","orbit","mark","contagio","recall","charge","leap","dash","e_blink"]:
				bloom(look,at+UP*.16,.63,t,look.form)
		"burst","explosion":
			# A salvo's individual hits are separate landing points, not new salvos.
			if event.kind=="explosion":
				bloom(look,at+UP*.105,r,t,"crater")
			elif look.kind not in ["rain","ult_deadly","storm"]:
				bloom(look,at+UP*.105,r,t,look.form)
			if look.kind in ["proj","fan","dash","leap","rain","ult_deadly","storm","e_blink"] or event.kind=="explosion":
				for i in 7:
					var v := radial(TAU*i/7.0)
					var base := at+UP*.11+v*r
					stroke(base,base-v*r*(.23-.19*t)+UP*sin(t*PI)*.29,.056,light)
		"heal","ward","haste","curse","pull","knock":
			var patterns := {"heal":"spring","ward":"bastion","haste":"cyclone","curse":"roots","pull":"infall","knock":"quake"}
			bloom(look,at+UP*.085,r,t,patterns[event.kind])
		"hit","critical":
			contact(look,at,r,t)
			if event.kind=="critical":
				for s: int in [-1,1]:
					var spike := (view_x+view_y*s)*r*(.27+.41*t)
					stroke(at-spike,at+spike,.087*(1-t),light)
		"blocked","guard","break":
			var center := at if event.kind=="blocked" else at+UP*.9
			for i in 6:
				var v := radial(TAU*i/6)
				var outer := center+v*r
				if event.kind=="break":
					var piece := outer+v*.48*t+UP*(t-1.5*t*t)
					stroke(piece,piece+v*.27+UP*.25,.113,ink)
				else:
					stroke(center+v*r*.35,outer+UP*.42*t,.065,light)
		"fire","poison","restore","wall":
			for i in 3:
				var v := radial(i*TAU/3+float(event.start)*5)
				if event.kind=="restore":
					var spark := at+v*r+UP*(t*.74+.15*i)
					stroke(spark-UP*.11,spark+UP*.11,.039,light)
					stroke(spark-view_x*.09,spark+view_x*.09,.034,light)
				elif event.kind=="fire":
					var ember := at+v*.25+UP*t*.62
					stroke(ember,ember+UP*.26-v*.14,.069*(1-t),light)
				elif event.kind=="poison":
					gem(at+v*(.23+.15*t)-UP*t*t*.65,.135*(1.0-t),ink)
				else:
					var pos := at+(v+UP)*r*t-UP*.24*t*t
					stroke(pos,pos+v*(1.0-t)*r*.47,.054*(1.0-t),light)
		"meteor":
			var head := at+(UP*6.3-aim*1.6)*(1-t*t)
			for i in 3:
				var flare := radial(i*TAU/3+spin)
				stroke(head+flare*.28,head+UP*(1.25+i*.48)-aim*.5+flare*.12,.16,ink)
				arc(at+UP*.1,r,spin*.33+i*TAU/3,1.6,.06)
			figure(look.figure,head,(aim-UP*2).normalized(),.85,spin)
		"well":
			bloom(look,at+UP*.1,r,t,"infall")
			gem(at+UP*.56,.24+t*.41,ink)
		"displace":
			var drift := (end-at).normalized()
			var crosswind := drift.cross(UP)*.21
			for s: int in [-1,1]:
				var offset := crosswind*s+UP*.18
				stroke(at.lerp(end,t)+offset,end+offset,.067*(1-t),ink)
				stroke(end+offset,end+UP*.18+drift*.14,.053,light)
		"path","jump","blink":
			var count := 6 if event.kind=="jump" else 3
			for j in count:
				var u := float(j)/count
				var v := (j+1.0)/count
				var p := at.lerp(end,u)+UP*.28
				var q := at.lerp(end,v)+UP*.28
				if event.kind=="jump":
					p+=UP*sin(PI*u)*.38
					q+=UP*sin(PI*v)*.38
				stroke(p,q,.093*(1.0-t),light)
				for s: int in [-1,1]:
					var offset := side*s*(.28+.22*t)
					stroke(p+offset,q+offset,.056,ink)
			if event.kind=="blink": seal(at+UP*(.7+t),.42,look)
		"chain","beam","drain","spread","bolt":
			var a := at+UP*.77
			var b := end+UP*.77
			if event.kind in ["chain","spread"]:
				fork(a,b,.057,spin)
				if event.kind=="chain" and look.family=="monje":
					figure("fist",a.lerp(b,t),(b-a).normalized(),.44,t)
				elif event.kind=="chain" and look.form=="fork":
					fork(b+UP*1.85,b,.05,spin)
			elif event.kind=="drain":
				var last := a
				for j in range(1,10):
					var u := j/9.0
					var point := a.lerp(b,u)+UP*sin(u*PI)*.62
					stroke(last,point,.039,ink)
					last=point
				gem(a.lerp(b,t)+UP*sin(t*PI)*.62,.17,light)
			else:
				if event.kind=="beam":
					beam(look,a,b,t)
				else:
					stroke(a,b,.046,ink)
					stroke(a,b,.026,light)
		"strike":
			stroke(at+UP*.1,at+UP*(2.9-t*2)-aim*.77,.13,ink)
			figure(look.figure,at+UP*(.52-.4*t),(aim-UP*3).normalized(),.45,t)
		"lightning":
			fork(at+UP*4.6+side*.42,at+UP*.15,.096,spin)

# Observe only enemies affected by this runtime. The enemy owns the three
# countdowns, including extensions, expiry, death and any early cancellation.
func track_status(actor: Node3D) -> void:
	if _status.size()<MAX_STATUS:
		_status[actor.get_instance_id()]=weakref(actor)

func _draw_status() -> void:
	for id in _status.keys():
		var mob = _status[id].get_ref()
		if not is_instance_valid(mob) or mob.is_queued_for_deletion() or not mob.health.alive() or (mob.skill_stun<=0 and mob.skill_mark<=0 and mob.skill_slow<=0):
			_status.erase(id)
			continue
		if used>=LIMIT: continue
		var at: Vector3 = mob.global_position
		opacity=.89
		if mob.skill_slow>0:
			# Converging ice teeth around the feet.
			for i in 5:
				var v := radial(i*TAU/5+.15*sin(time*2.0))
				stroke(at+v*.46+UP*.06,at+v*.32+UP*(.36+.07*sin(time*5+i)),.065,Color("#83dfff"))
		if mob.skill_stun>0:
			for i in 3:
				gem(at+UP*1.94+radial(time*5+TAU*i/3)*.38,.136,Color("#ffec76"))
		if mob.skill_mark>0:
			var point := at+UP*(1.57+.052*sin(time*4))
			for s: int in [-1,1]:
				stroke(point+view_x*s*.22+view_y*.23,point,.052,Color("#ff91fa"))
				stroke(point+view_x*s*.15-view_y*.07,point-view_y*.23,.043,Color("#ff91fa"))

func _prune_anchors(list: Array[Dictionary]) -> void:
	for i in range(list.size()-1,-1,-1):
		var node: Node3D = list[i].node.get_ref()
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			list.remove_at(i)

func _draw_events(events: Array[Dictionary]) -> void:
	for i in range(events.size()-1,-1,-1):
		var event := events[i]
		if time-event.start>=event.life:
			events.remove_at(i)
		elif used<LIMIT:
			_pulse(event)

func paint(origin: Vector3, shield: bool, ward: bool, buff: bool, ultimate: bool) -> void:
	if not shield: _auras.erase("shield")
	if not ward: _auras.erase("ward")
	if not buff: _auras.erase("buff")
	if not ultimate: _auras.erase("ultimate")
	_prune_anchors(_moving)
	_prune_anchors(_lasting)
	if _moving.is_empty() and _lasting.is_empty() and _pulses.is_empty() and _sparks.is_empty() and _auras.is_empty() and _status.is_empty():
		if used>0: clear()
		return
	if not is_inside_tree(): return
	start_frame()
	# Game objects always retain their positions. On overload drop decorative
	# particles before readability of travelling attacks and local protection.
	for trace in _moving:
		if used>=LIMIT: break
		if not trace.look.is_empty(): _anchor(trace)
	for tag in _auras:
		var look: Dictionary = _auras[tag]
		_tint(look,.69)
		if tag=="shield" or tag=="ward":
			for i in 3:
				var angle := i*TAU/3+time*(1.4 if tag=="shield" else -.86)
				var base := origin+UP*(.52 if tag=="shield" else .19)
				arc(base,.83,angle,1.78,.042,.26)
				if tag=="shield":
					var facet := base+radial(angle)*.83+UP*.32
					if look.family=="asesino":
						stroke(facet-UP*.39,facet+UP*(.66+.33*sin(time*5+i)),.165,ink)
					else:
						figure(look.figure,facet,radial(angle),.3,time)
		else:
			for i in 3:
				var tip := origin+radial(i*TAU/3+time*1.6)*.66
				stroke(tip,tip+UP*(.56+.25*sin(i+time*4)),.049,ink)
			if tag=="ultimate": seal(origin+UP*2.18,.38,look)
	for trace in _lasting:
		if used>=LIMIT: break
		if not trace.look.is_empty() and trace.kind!="infection": _anchor(trace)
	_draw_events(_pulses)
	_draw_status()
	for trace in _lasting:
		if used>=LIMIT: break
		if not trace.look.is_empty() and trace.kind=="infection": _anchor(trace)
	_draw_events(_sparks)
	finish_frame()
