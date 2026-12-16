extends "res://scripts/expeditions_c/skills/strokes.gd"
## Silhouettes are local to the real trajectory. The visual never moves an anchor.
func figure(kind: String, at: Vector3, heading: Vector3, size: float, age: float) -> void:
	var f := heading.normalized()*size
	var side := f.cross(UP).normalized()*size
	if side.length_squared()<.00001: side=Vector3.RIGHT*size
	var h := UP*size
	var w := size*.1
	match kind:
		"arrow","spear","bone":
			stroke(at-f*.88,at+f*.92,w*.5,ink)
			for sign_x in [-1.0,1.0]:
				var wing := side*float(sign_x)
				stroke(at+f,at+f*.42+wing*.25,w,light)
				if kind=="bone":
					gem(at-f*.72+wing*.14,.19*size,light)
					stroke(at-f*.6,at+wing*.34,w,light)
				elif kind=="arrow":
					stroke(at-f*.45,at-f*.84+wing*.2,w*.75,light)
				else:
					stroke(at+f*.42+wing*.25,at+f*.25,w*.8,light)
		"hammer","axe":
			f=f.rotated(UP,age*12)
			side=side.rotated(UP,age*12)
			stroke(at-f*.86,at+f*.45,w,ink)
			stroke(at+f*.34-side*.53,at+f*.34+side*.53,w*3.2,light)
			for sign_x: int in [-1,1]:
				var head := at+f*.34+side*sign_x*.45
				stroke(head-f*.27,head+f*.27,w*1.6,ink)
				if kind=="axe": stroke(head+f*.2,head-f*.52+side*sign_x*.23,w,light)
		"blade","moon","feather","horn","fang":
			var span := .78 if kind=="blade" else 1.2
			stroke(at-f*.54,at+f*span,w*1.55,light)
			if kind=="blade": stroke(at-f*.3-side*.35,at-f*.3+side*.35,w,ink)
			for sign_x: int in [-1,1]:
				var tip := at-f*.51+side*sign_x*.57
				if kind=="moon" or kind=="horn":
					stroke(at+f*.48,tip,w*1.7,ink)
					stroke(tip,tip-f*.4,w,light)
				elif kind=="fang":
					stroke(at-f*.23,at+f*.29+side*sign_x*.35,w,ink)
				elif kind=="feather":
					for j in 3:
						stroke(at+f*(.75-j*.32),tip+f*(.73-j*.32),w*.75,ink)
		"fire":
			gem(at,size*.44,light)
			for i in 4:
				var edge := side*cos(age*17+i*1.57)+h*sin(age*17+i*1.57)
				stroke(at+f*.36,at+edge*.32,w*1.8,ink)
				stroke(at+edge*.32,at-f*(.62+.15*i)+edge*.15,w*1.4,ink if i%2 else light)
		"fist","palm":
			stroke(at-f*.72,at,w*2.3,ink)
			for i in 4:
				var joint := at+side*(i-1.5)*.2
				stroke(at-f*.15,joint+f*.23,w*1.25,ink)
				stroke(joint,joint+f*(.81-absf(i-1.4)*.18 if kind=="palm" else .37),w,light)
			stroke(at-f*.18,at+side*.5+f*.18,w,light)
		"skull":
			var crown := at+view_y*size*.48
			var jaw := at-view_y*size*.55
			for s: int in [-1,1]:
				var brow := at+view_x*size*.47*s+view_y*size*.2
				var cheek := brow-view_y*.44*size
				stroke(crown,brow,w*1.7,light)
				stroke(brow,cheek,w*1.6,ink)
				stroke(cheek,jaw,w*1.4,light)
				stroke(at,at+view_x*size*.26*s+view_y*size*.13,w*.79,light)
				stroke(jaw+view_x*size*.12*s,jaw+view_x*size*.12*s+view_y*size*.25,w,ink)
		"ray","spark":
			fork(at-f,at+f,w*.79,age*16)
			if kind=="spark": stroke(at-side*.4,at+side*.4,w,light)
		"prism","shard","star","crest":
			var count := 5 if kind=="star" else (3 if kind=="shard" else 4)
			gem(at,size*.43,light)
			for i in count:
				var end := at+radial(i*TAU/count+age*4.5)*size*(.75 if kind=="star" else .42)
				stroke(at+h*.6,end,w,ink)
				stroke(end,at-h*(.95 if kind=="crest" else .45),w*.72,light)

func companion(pos: Vector3, look: Dictionary, age: float, fixed: bool) -> void:
	var step := sin(age*7)
	var core := pos+UP*(.28+.065*step)
	if fixed:
		for i in 3:
			var foot := pos+radial(i*TAU/3)*.53-UP*.54
			stroke(foot,core,.145,ink)
		figure(look.figure,core+UP*.32,radial(age*2),.63,age)
		arc(core,.5,age*3,4,.046)
		return
	# Spectral sentinels, with jointed limbs and a class-specific mantle.
	var x := view_x
	gem(core+UP*.48,.22,light)
	stroke(core-UP*.43,core+UP*.29,.22,ink)
	for sign_x in [-1.0,1.0]:
		var side := x*float(sign_x)
		var shoulder := core+side*.32+UP*.19
		var elbow := core+side*.38-UP*.08
		stroke(core+UP*.17,shoulder,.1,light)
		stroke(shoulder,elbow,.067,ink)
		stroke(elbow,elbow+side*.13+UP*step*.13+Vector3.BACK*.21,.061,light)
		if look.family=="paladin":
			if look.figure=="crest":
				stroke(elbow,elbow-UP*.41+side*.15,.19,ink)
			for i in 4:
				stroke(shoulder,shoulder+side*(.46+i*.12)+UP*(.88-i*.21+.12*step),.085,light if i%2==0 else ink)
		elif look.family=="nigromante":
			if look.figure=="bone":
				stroke(elbow-UP*.29,elbow+UP*.85,.043,light)
				gem(elbow+UP*.87,.124,ink)
			for i in 3:
				stroke(core-UP*i*.105,core+side*(.26-i*.039)-UP*(.07+i*.105),.045,light)
			var knee := core-UP*.54+side*.16+Vector3.BACK*step*.13*float(sign_x)
			stroke(core-UP*.29,knee,.075,ink)
			stroke(knee,core-UP*.84+side*.19,.062,light)
		else:
			stroke(shoulder,core-UP*.86+side*(.34+step*.09),.19,ink)

func trail(trace: Dictionary, at: Vector3, style: Dictionary, age: float) -> void:
	var points: PackedVector3Array = trace.tail
	var heading: Vector3 = trace.heading
	if not points.is_empty() and at.distance_squared_to(points[0])>.00001:
		heading=(at-points[0]).normalized()
		trace.heading=heading
	if points.is_empty() or at.distance_squared_to(points[0])>.007:
		points.insert(0,at)
		if points.size()>7: points.resize(7)
		trace.tail=points
	for i in range(1,points.size()):
		var k := 1.0-i/8.0
		stroke(points[i-1],points[i],.078*k,light.lerp(ink,1.0-k))
		if i%2==0:
			gem(points[i]+UP*(.045*i),.047*k,light)
	if style.form=="cyclone" and points.size()>1:
		arc(at,.32,age*17,4.2,.042,.23,5)
	elif style.form=="lance":
		for s: int in [-1,1]:
			var shoulder := at+heading.cross(UP)*s*.146
			stroke(shoulder,at-heading*.73,.045,ink)
	elif style.form=="wheel":
		gem(at-UP*.26,.077,light)
	if trace.kind=="boomer":
		arc(at,.44,age*20,2.4,.113)
		arc(at,.44,age*20+PI,2.4,.113)
		heading=radial(age*20)
	figure(style.figure,at,heading,.52 if trace.kind=="flight" else .56,age)

# Each channel has its own flow. Both endpoints come from the gameplay query.
func beam(look: Dictionary, a: Vector3, b: Vector3, t: float) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(UP)
	var spin := TAU*t
	stroke(a,b,.13,ink)
	stroke(a,b,.049,light)
	if look.family=="cazador":
		for i in 4:
			var center := a.lerp(b,fmod(i*.25+t,1.0))
			for s: int in [-1,1]:
				stroke(center-axis*.42+side*.19*s,center,.061,light)
	elif look.family=="arcanista":
		for i in 12:
			var center := a.lerp(b,(i+.5)/12)
			var spike := center+(side*(1 if i%2 else -1)+UP*.64)*(.36+.17*sin(spin+i))
			stroke(center-axis*.18,spike,.095,ink)
			stroke(spike,center+axis*.26,.047,light)
	elif look.family=="paladin":
		for i in 4:
			var center := a.lerp(b,(i+.5)/4)
			var reach := .4*sin(t*PI)
			stroke(center-UP*reach,center+UP*reach,.085,light)
			stroke(center-side*reach,center+side*reach,.071,light)
		figure("star",a.lerp(b,t),axis,.68,spin)
	else:
		var harvest: bool = look.family=="nigromante"
		for j in 2:
			var last := a
			for i in range(1,13):
				var u := i/12.0
				var angle := u*TAU*2+spin+PI*j
				var point := a.lerp(b,u)+(side*cos(angle)+UP*sin(angle))*.22*sin(PI*u)
				stroke(last,point,.036,light)
				last=point
		if harvest:
			for i in 4: gem(b.lerp(a,fmod(t+i*.25,1.0)),.143,light)
		else: figure("palm",a.lerp(b,t),axis,.7,spin)

# Contact is local to the struck actor. It never guesses targets or damage.
func contact(look: Dictionary, at: Vector3, r: float, t: float) -> void:
	var aim: Vector3 = look.aim
	var side := aim.cross(UP)
	var reach := r*(.45+.6*t)
	var width := .076*(1-t)
	match look.family:
		"guerrero":
			for i in 4:
				var v := radial(TAU*i/4.0)
				var chip := at+v*reach+UP*(.34-t)*t
				stroke(chip,chip+v*r*.42+UP*.17,width*1.52,light if i%2 else ink)
		"cazador":
			for i in 3:
				var tail := at+(side*(i-1)+aim*.79)*reach
				stroke(tail,tail+aim*.28,width,light)
		"arcanista":
			for i in 4:
				gem(at+radial(TAU*i/4+t)*reach+UP*t*.4,width*2.4,ink if i%2 else light)
		"paladin":
			stroke(at-UP*reach,at+UP*reach,width*1.42,light)
			stroke(at-view_x*reach*.62,at+view_x*reach*.62,width,ink)
		"asesino":
			for i in 3:
				var line := at+view_x*(i-1)*.17
				var slash := (view_x*.52+view_y)*reach*.71
				stroke(line-slash,line+slash,width*.83,light if i==1 else ink)
		"nigromante":
			for i in 3:
				var tip := at+radial(i*TAU/3+t*3)*reach
				stroke(tip,tip+UP*(.24+t*.27)-aim*.24,width,ink)
				gem(tip,width*1.58,light)
		"monje":
			for i in 2: arc(at,reach,t*3+i*PI,2.31,width,.18,5)
