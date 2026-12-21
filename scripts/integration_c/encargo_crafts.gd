extends RefCounted
## Props share the town's MultiMesh batches and its existing central plinth.
## Local Y starts at the top of the stone, +Z faces the arrival street.
const OAK := Color("67422c")
const BRASS := Color("dcac5c")
const IRON := Color("383b40")
const WATER := Color("488b95")
const LIGHT := Color("ffdc96")
var _add: Callable
var _base: Vector3

func _piece(x: float,y: float,z: float,w: float,h: float,d: float,tint: Color,
		shape: String = "box",roll: float = 0.0) -> void:
	_add.call(_base+Vector3(x,y,z),Vector3(w,h,d),tint,0.0,shape,roll)

func _wheel(y: float,z: float,r: float,count: int,tint: Color,x: float = 0.0) -> void:
	for i in count:
		var a := TAU*i/count
		_piece(x-sin(a)*r,y+cos(a)*r,z,6.5*r/count,.17,.19,tint,"box",a)

func _frame(w: float,h: float,tint: Color) -> void:
	for side in [-1,1]:
		_piece(side*w/2,h*.5,0,.28,h,.44,tint)
	_piece(0,h,0,w+.52,.26,.54,tint)

func build(call_part: Callable,kind: String,place: Vector3,stone: Color,dark: Color,dye: Color) -> void:
	_add = call_part
	_base = place+Vector3.UP*.52
	match kind:
		"mill":
			_piece(0,1.32,0,1.45,2.64,1.45,stone,"round")
			_piece(0,3.13,0,2.12,1.1,2.12,dark,"spire")
			for i in 4:
				var a := i*PI/2+.6
				_piece(-sin(a)*.86,2.15+cos(a)*.86,.84,.14,1.75,.15,OAK,"box",a)
				_piece(-sin(a)*1.2,2.15+cos(a)*1.2,.96,.48,1.1,.1,dye,"box",a)
		"mushrooms":
			for i in 8:
				var x := sin(i*2.4)*.94
				var z := cos(i*2.4)*.94
				var h := .78+.44*(i%4)
				_piece(x,h*.5,z,.25,h,.25,stone,"round")
				_piece(x,h,z,1.07,.15,1.07,LIGHT,"round")
				_piece(x,h+.25,z,1.13,.48,1.13,dye if i%2 else dark,"spire")
		"sluice":
			_frame(2.12,2.87,OAK)
			_piece(0,.18,0,2.2,.3,1.86,WATER)
			for i in 4:
				_piece(0,.99+i*.38,0,1.95,.34,.4,stone)
			_piece(0,2.85,0,.16,1.55,.16,IRON)
			_piece(0,3.62,0,1.1,.12,.12,BRASS)
		"tree":
			_piece(0,1.35,0,.68,2.7,.68,OAK,"round")
			for i in 5:
				var a := i*TAU/5
				_piece(.57*sin(a),1.6,.6*cos(a),.25,1.41,.27,OAK,"box",-.8*sin(a))
				_piece(.91*sin(a),2.78,.98*cos(a),1.3,1.56,1.21,dye if i%2 else dark,"spire")
			_piece(0,3.6,0,1.86,1.94,1.86,dark,"spire")
		"jars":
			for i in 3:
				var x := (i-1)*.86
				var h := 1.82 if i==1 else 1.18
				_piece(x,h*.5,0,.8,h,.83,stone,"round")
				_piece(x,h,0,.53,.43,.53,dark,"round")
				_piece(x,h+.21,0,.7,.14,.7,dye,"round")
				_piece(x,h+.29,0,.48,.035,.48,WATER,"round")
		"vanes":
			_piece(0,1.9,0,.23,3.8,.23,OAK)
			for i in 4:
				var x := .62 if i%2 else -.62
				_piece(x,1.1+i*.72,0,1.27,.39,.1,dye if i%2 else dark)
				_piece(x*1.95,1.1+i*.72,0,.39,.39,.15,BRASS,"box",PI*.25)
		"aqueduct":
			for i in 3:
				_piece((i-1)*1.19,1.37,0,.39,2.74,.81,stone)
				_piece((i-1)*1.19,2.54,0,.68,.42,.99,dark)
			for z in [-.46,.46]:
				_piece(0,2.91,z,3.3,.52,.18,stone)
			_piece(0,2.95,0,3.3,.11,.82,WATER)
			_piece(-1.57,1.48,0,.12,2.96,.73,WATER)
		"glass":
			_frame(2.42,2.92,BRASS)
			for i in 7:
				var h := 1.95-absf(i-3)*.32
				_piece((i-3)*.31,2.77-h/2,0,.22,h,.24,dye.lightened(i*.07),"round")
				_piece((i-3)*.31,2.76-h,0,.26,.11,.28,BRASS)
		"scales":
			_piece(0,1.6,0,.24,3.2,.24,IRON)
			_piece(0,2.76,0,2.76,.14,.22,BRASS,"box",.16)
			for x in [-1,1]:
				for z in [-.31,.31]:
					_piece(x,2.06+x*.16,z,.04,1.4,.04,BRASS)
				_piece(x,1.39+x*.16,0,1.01,.17,1.01,BRASS,"round")
		"boiler":
			_piece(0,.34,0,2.36,.68,2.36,dark,"round")
			_piece(0,1.38,0,1.98,1.59,1.98,BRASS,"round")
			for i in 3:
				_piece(0,.74+i*.68,0,2.1,.13,2.1,IRON,"round")
			_piece(0,2.71,0,.57,1.08,.57,IRON,"round")
			_piece(0,.47,1.15,.68,.46,.1,LIGHT)
		"bridge":
			for i in 9:
				_piece((i-4)*.33,1.66-absf(i-4)*.27,0,.37,.28,1.62,stone)
			for z in [-.61,.61]:
				_piece(0,2.38,z,3.08,.14,.14,OAK)
				for x in [-1,1]:
					_piece(x,1.26,z,.12,2.52,.12,OAK)
		"clock":
			_frame(1.62,3.2,dark)
			_wheel(2,.35,1.15,16,BRASS)
			for a in [.43,-1.2]:
				_piece(-sin(a)*.48,2+cos(a)*.48,.54,.12,1,.16,dye,"box",a)
			_piece(0,2,.69,.26,.26,.22,LIGHT)
		"keys":
			_frame(2.5,3.46,OAK)
			for x in [-.64,.64]:
				_wheel(2.68,0,.49,10,BRASS,x)
				_piece(x,1.47,0,.15,1.55,.18,BRASS)
				for i in 2:
					_piece(x+.2,.82+i*.37,0,.48,.18,.18,BRASS)
		"boat":
			_piece(0,.23,0,2.52,.44,.99,OAK)
			_piece(0,1.9,0,.16,3.8,.14,OAK)
			for i in 6:
				_piece(.48-i*.08,.8+i*.42,0,1.9-i*.26,.39,.13,dye if i%2 else stone)
			for side in [-1,1]:
				_piece(side*1.25,.48,0,.39,.95,.96,OAK,"box",-.63*side)
		"archive":
			_frame(2.3,2.94,OAK)
			for i in 5:
				_piece(0,.23+i*.53,0,2.14,.1,.93,dark)
				for j in 6:
					_piece((j-2.5)*.32,.48+i*.53,0,.27,.39,.76,BRASS if (i+j)%3 else stone)
			_piece(0,3.35,0,3.15,.69,1.88,dark,"roof")
		"anvil":
			_piece(0,.6,0,1.68,1.2,1.68,OAK,"round")
			_piece(0,1.32,0,1.91,.3,1.21,IRON)
			_piece(0,1.79,0,.91,.78,1,IRON)
			_piece(.34,2.19,0,2.11,.48,1.14,IRON)
			for i in 4:
				_piece(-.77-i*.21,2.25,0,.25,.38-i*.07,.85-i*.16,IRON)
		"lamps":
			for x in [-.81,.81]:
				_piece(x,1,0,.35,2,.35,dark)
				_piece(x,2.35,0,.79,1.26,.79,LIGHT if x>0 else dye,"round")
				_piece(x,3.24,0,1.29,.68,1.29,BRASS,"spire")
				for i in 3:
					_piece(x,1.78+i*.56,0,.93,.1,.93,BRASS,"round")
		"seal":
			_wheel(1.8,0,1.39,18,stone)
			_wheel(1.8,0,.99,12,dye)
			for i in 3:
				_piece(0,1.8,0,.12,2.8,.15,BRASS,"box",PI*i/3)
			_piece(0,1.8,.18,.51,.51,.22,LIGHT,"box",PI*.25)
		"beacon":
			for i in 5:
				var w := 1.71-i*.19
				_piece(0,.31+i*.61,0,w,.61,w,stone if i%2 else dark,"round")
			_piece(0,3.37,0,.82,.81,.82,LIGHT,"round")
			_piece(0,4.11,0,1.45,.72,1.45,dye,"spire")
		"winch":
			_frame(2.29,3.45,IRON)
			_wheel(2.57,.44,.76,12,BRASS)
			_piece(0,2.57,.44,1.58,.14,.12,OAK)
			for x in [-.7,.7]:
				_piece(x,1.82,.47,.065,1.88,.065,BRASS)
				_piece(x,.66,.47,.62,.84,.63,dye if x>0 else stone)
