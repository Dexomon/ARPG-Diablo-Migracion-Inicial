extends "res://scripts/expeditions_c/skills/figures.gd"
## One batch per arena/region. The red gameplay telegraph remains authoritative.
## All start positions, shapes and directions come from a committed plan.
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const ACTIVE := &"edran_enemy_fx"
var _swings := {}

func _ready() -> void:
	super._ready()
	process_physics_priority=50
	set_physics_process(false)

func arm(actor: Node3D, plan: Dictionary, duration: float, style: Array) -> void:
	_swings[actor.get_instance_id()]={"actor":weakref(actor),"plan":plan.duplicate(),
		"duration":duration,"elapsed":-1.0,"ink":Color(style[2]),"light":Color(style[3]),
		"effect":style[1],"hit":false,"contact":Vector3.ZERO}
	set_physics_process(true)

func release(actor: Node3D, hit: bool, point: Vector3) -> void:
	var swing: Dictionary = _swings.get(actor.get_instance_id(),{})
	if swing.is_empty() or swing.elapsed>=0: return
	swing.elapsed=0.0
	swing.hit=hit
	swing.contact=point

func cancel(actor: Node3D) -> void:
	_swings.erase(actor.get_instance_id())

func _physics_process(delta: float) -> void:
	start_frame()
	for id in _swings.keys():
		var swing: Dictionary = _swings[id]
		var actor = swing.actor.get_ref()
		if not is_instance_valid(actor) or actor.is_queued_for_deletion() or actor.get_parent()!=get_parent():
			_swings.erase(id)
			continue
		ink=swing.ink
		light=swing.light
		if swing.elapsed<0:
			if actor.attack_plan.is_empty():
				_swings.erase(id)
				continue
			if used<LIMIT:
				prepare(swing.plan,swing.effect,clampf(1.0-actor.timer/swing.duration,0,1))
		else:
			var t: float = swing.elapsed/.34
			if t>=1:
				_swings.erase(id)
				continue
			swing.elapsed+=delta
			if used>=LIMIT: continue
			opacity=(1.0-t*t)*(.97 if swing.hit else .69)
			impact(swing.plan,swing.effect,t)
			if swing.hit:
				for i in 5:
					var v := radial(i*TAU/5)+UP*.42
					var tip: Vector3 = swing.contact+UP*.73+v*t*.66
					stroke(tip,tip+v*.27*(1-t),.053,light)
	finish_frame()
	if _swings.is_empty(): set_physics_process(false)

func prepare(p: Dictionary, effect: String, t: float) -> void:
	var at: Vector3 = p.origin+UP*.1
	var forward: Vector3 = p.forward
	var side := forward.cross(UP)
	var reach: float = p.range
	var r: float = p.radius
	var spin := t*TAU
	opacity=.38+.56*t
	# The closing accents only count time. The flat area underneath always
	# shows the full reach, also for a disk that can strike behind its caster.
	match p.shape:
		"line":
			var focus := at+UP*.96+forward*.4
			for s: int in [-1,1]:
				var edge := side*s*r*.88
				stroke(at+edge,at+edge+forward*reach,.038,ink)
				for i in 2:
					var tip := at+forward*reach*(.2+i*.4+t*.31)
					stroke(tip+edge-forward*.34,tip,.046,light)
			if effect in ["bolt","barb"]:
				var wrist := focus+forward*.38
				for s: int in [-1,1]:
					var limb := wrist+UP*s*.52-forward*.23
					stroke(wrist,limb,.056,ink)
					stroke(limb,focus-forward*t*.32,.019,light)
				figure("arrow" if effect=="bolt" else "bone",focus-forward*t*.23,forward,.42,t)
			else:
				gem(focus,.17+.21*t,light)
				for i in 3:
					var v := side*cos(spin+i*TAU/3)+UP*sin(spin+i*TAU/3)
					stroke(focus+v*(.51-.16*t),focus+v*.16+forward*.16,.068,ink)
		"arc":
			var half := deg_to_rad(Attacks.HALF_ANGLE)
			for s: int in [-1,1]:
				var v := forward.rotated(UP,half*s)
				stroke(at,at+v*reach,.05,ink)
				var old := at+v*reach
				for i in range(1,7):
					var point := at+forward.rotated(UP,half*s*(1-t*i/6.0))*reach
					stroke(old,point,.063,light)
					old=point
			if effect=="flame": figure("fire",at+UP*1.49+forward*.8,forward,.39+t*.33,t)
		"circle","disk":
			var center: Vector3 = p.center+UP*.1 if p.shape=="circle" else at
			var radius := r if p.shape=="circle" else reach
			var count := 6 if p.shape=="circle" or effect=="pulse" else 3
			for i in count:
				var v := radial(i*TAU/count+spin*.19)
				var tip := center+v*radius
				stroke(tip,tip-v*(.14+.56*t),.063,light)
				if p.shape=="circle" or effect=="pulse":
					gem(tip+UP*(.19+.35*t),.095+.05*t,ink)
			if p.shape=="circle":
				var high := center+UP*(2.75-1.63*t*t)
				figure("prism" if effect in ["prism","vortex"] else "fire",high,Vector3.DOWN,.28+.43*t,t)
				for i in 3:
					stroke(high,center+radial(spin+i*TAU/3)*radius*(1-t),.031,ink)
			elif effect=="pulse":
				for i in 4: arc(at,1+t,spin+i*PI*.5,1.27,.094,t*1.29,5)
			else:
				for s: int in [-1,1]:
					var claw := at+forward*.46+UP*.74+side*s*(.57-.39*t)
					stroke(claw,claw+UP*.22+forward*(.16+.18*t),.065,ink)

func impact(p: Dictionary, effect: String, t: float) -> void:
	var at: Vector3 = p.origin+UP*.11
	var forward: Vector3 = p.forward
	var side := forward.cross(UP)
	var r: float = p.range
	var k := 1.0-(1.0-t)*(1.0-t)
	var lift := .2+sin(PI*t)
	if p.shape=="line":
		_line(at+UP*.84,forward,r,effect,t)
	elif p.shape=="arc":
		_sweep(at,forward,r,effect,t)
	elif p.shape=="circle":
		_eruption(p.center+UP*.11,p.radius,effect,t)
	elif effect=="pulse" or effect=="crown":
		for i in 10:
			var a := TAU*i/10
			var edge := at+radial(a)*r
			stroke(at+radial(a)*r*k,edge+UP*lift*(1.31 if i%2 else .61),.116,ink)
			arc(at,r*(.53+.47*k),a,.58,.082,lift*.32,4)
			gem(edge+UP*lift,.21,light)
	else:
		_melee(at+UP*.48,forward,side,r,effect,t)

func _line(at: Vector3, f: Vector3, reach: float, effect: String, t: float) -> void:
	var side := f.cross(UP)
	var end := at+f*reach
	if effect in ["bolt","barb"]:
		stroke(at,end,.045,ink)
		var point := at.lerp(end,.24+.76*minf(t*4,1))
		figure("arrow" if effect=="bolt" else "bone",point,f,.57,t)
		if effect=="barb":
			for i in 5:
				var rib := at.lerp(end,(i+.35)/5)
				stroke(rib,rib-f*.25+side*.22,.053,light)
		return
	var last := at
	for i in range(1,13):
		var u := i/12.0
		var phase := t*TAU+u*TAU*2
		var point := at.lerp(end,u)+(side*cos(phase)+UP*sin(phase))*.3*sin(PI*u)
		stroke(last,point,.105,ink)
		if effect=="cinder":
			stroke(point,point-f*.28+UP*.31,.078,light)
		elif effect=="tendril":
			stroke(point,at.lerp(end,u),.05,light)
		last=point
	if effect=="cinder": figure("fire",at.lerp(end,minf(1,t*4)),f,.57,t)

func _sweep(at: Vector3, f: Vector3, reach: float, effect: String, t: float) -> void:
	var half := deg_to_rad(Attacks.HALF_ANGLE)
	var k := 1-(1.0-t)*(1.0-t)
	var lift := sin(PI*t)
	var count := 12 if reach>4 else 8
	var previous := at
	for i in range(count+1):
		var u := float(i)/count
		var ray := f.rotated(UP,lerpf(-half,half,u))
		var point := at+ray*reach
		var ridge := at+ray*reach*(.57+.42*k)
		match effect:
			"flame":
				var flare := ridge+UP*(.3+lift*(1.6-absf(u-.5)*2))
				stroke(at+UP*1.53+f,flare,.19,ink)
				stroke(flare,point+UP*.13,.118,light)
				stroke(point,point+UP*(.31+lift*(.7+.3*cos(i*5))),.142,ink)
			"web":
				if i%2==0: stroke(at+UP*.74,point,.035,light)
				if i>0:
					for radius in [.38,.68,.96]:
						var ring := float(radius)
						var sag := at.lerp(previous.lerp(point,.5),ring*.88)+UP*.12
						stroke(at.lerp(previous,ring),sag,.045,ink)
						stroke(sag,at.lerp(point,ring),.045,light)
			"cleave":
				if i>0:
					var blade := at.lerp(previous,.97)+UP*(.35+u*.41)
					stroke(blade,point+UP*(.38+u*.41),.115,light)
					stroke(at+UP*.81,point+UP*.56,.035,ink)
			"roots":
				var branch := ridge+UP*lift*.65+ray.cross(UP)*.14
				stroke(at,branch,.097,ink)
				stroke(branch,point+UP*(.21+lift),.067,light)
				stroke(branch,branch+ray*.36+UP*.48,.053,ink)
			"smash","crags":
				stroke(at,ridge,.057,light)
				stroke(ridge,point+UP*(.24+lift*(.39 if effect=="smash" else .96)),.137,ink)
				if effect=="crags": gem(point+UP*lift,.22,light)
				elif i>0: stroke(previous,point,.082,ink)
		previous=point

func _eruption(at: Vector3, radius: float, effect: String, t: float) -> void:
	var lift := sin(PI*t)
	var spin := t*TAU
	var count := 10 if effect in ["vortex","volcano"] else 6
	for i in count:
		var angle := TAU*i/count
		var v := radial(angle)
		var edge := at+v*radius
		var rise := .38+lift*(1.36+.33*cos(i*2.6))
		match effect:
			"vortex":
				var last := edge
				for j in range(1,7):
					var u := j/6.0
					var next := at+radial(angle+u*(1.5+spin*.34))*radius*(1-u)+UP*u*rise
					stroke(last,next,.06+.07*u,ink.lerp(light,u))
					last=next
			"lava","volcano":
				var vent := at+v*radius*(.29+.46*t)
				stroke(at,edge,.061,ink)
				stroke(vent,vent+UP*rise+v*.36,.164,light)
				if effect=="volcano":
					stroke(edge,edge+UP*rise*.73,.25,ink)
					gem(vent+UP*lift*2.62+v*radius*.44,.26,light)
			"prism":
				var tip := at+v*radius*.53+UP*rise
				stroke(edge,tip,.127,ink)
				stroke(tip,at+radial(angle+TAU/count)*radius,.067,light)
				stroke(tip,at+UP*2.33,.048,ink)

func _melee(at: Vector3, f: Vector3, side: Vector3, r: float, effect: String, t: float) -> void:
	var k := 1.0-(1.0-t)*(1.0-t)
	var point := at+f*r*(.64+.34*k)
	var lift := sin(PI*t)
	match effect:
		"jaws","frost","venom":
			for s: int in [-1,1]:
				var root := at+side*.32*s
				var jaw := point+side*.14*s
				stroke(root,jaw+UP*(.41-.26*k),.082,ink)
				stroke(jaw+UP*(.41-.26*k),jaw-UP*.23,.064,light)
				if effect=="frost":
					for i in 3:
						var spike := jaw+side*s*.24*i-f*i*.24
						stroke(spike-UP*.51,spike+UP*(.14+.42*lift),.103,light)
				elif effect=="venom":
					for i in 3: gem(jaw+side*s*.19*i-UP*k*.38,.135*(1-t),ink)
		"sting":
			var hook := at-f*.38+UP*1.4
			stroke(at,hook,.109,ink)
			stroke(hook,point+UP*.28,.087,light)
			figure("fang",point,(f-UP).normalized(),.5,t)
		"hex","shroud","splash":
			for i in 6:
				var v := radial(TAU*(i/6.0+t*.21))
				var edge := at+v*r*(.36+.58*k)-UP*.4
				if effect=="splash":
					gem(edge+UP*.68*lift,.18,light)
					stroke(at,edge,.076,ink)
				elif effect=="hex":
					stroke(edge,edge+UP*lift,.051,light)
					stroke(edge,at-v*r*.48+UP*.29,.064,ink)
				else: arc(edge,.28,i+t*TAU,3.41,.061,.88,5)
		"claws","wing","bone","slash":
			var n := 3 if effect=="claws" else (2 if effect=="wing" else 1)
			for j in n:
				var last := at+UP*.84
				for i in 7:
					var u := i/6.0
					var sign_x := -1.0 if j==1 and effect=="wing" else 1.0
					var tip := at+f.rotated(UP,(u-.5)*sign_x*1.81)*r*(.69+.28*k)+UP*(.65-u*.94+j*.19)
					stroke(last,tip,.092,ink)
					if effect=="bone" and i%2==0: gem(tip,.13,light)
					elif i>0: stroke(last+UP*.064,tip+UP*.064,.043,light)
					last=tip
