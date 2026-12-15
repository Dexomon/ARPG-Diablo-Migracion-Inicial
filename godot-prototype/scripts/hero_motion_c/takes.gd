extends RefCounted
## Normalized time, lean, yaw, bank, right arm (raise, elbow, open),
## left arm, right leg (hip, flex), left leg, extra elevation in metres.
## +X forward, +Y up, +Z anatomical right. Angles in degrees.
const REST := [0,3,0,0, -5,20,9, -4,18,9, 6,9, 3,8,0]
const BASIC := {
	"guerrero":"cleave","cazador":"draw","arcanista":"cast","paladín":"smash",
	"asesino":"slash","nigromante":"reap","monje":"palm"
}
const TAKES := {
	"cleave":[
		[0.24,-8,-42,-9,110,43,31,36,60,21,28,46,21,20,0],
		[0.36,2,-19,-6,119,26,24,38,35,17,23,39,26,19,0],
		[0.458333,19,24,6,87,8,7,8,46,24,8,28,35,30,0],
		[0.62,24,48,12,41,15,13,-16,62,35,10,35,37,39,0],
		[0.81,11,18,5,14,23,13,-9,41,16,9,21,14,19,0]],
	"smash":[
		[0.23,-13,-20,-7,136,29,9,72,55,12,36,58,26,33,0],
		[0.34,-5,-5,0,148,13,13,83,36,12,30,43,37,34,0.035],
		[0.458333,26,13,3,75,8,5,65,11,6,13,31,43,44,0],
		[0.60,36,19,8,42,12,7,30,23,8,12,53,52,69,0],
		[0.79,14,7,4,18,31,10,14,28,12,10,24,18,27,0]],
	"slash":[
		[0.22,15,-38,-14,-30,70,53,45,31,23,21,54,43,47,0],
		[0.36,21,-16,-8,30,56,40,28,40,29,15,54,43,45,0],
		[0.458333,21,32,6,96,12,13,-18,48,42,6,32,37,35,0],
		[0.61,19,40,7,61,19,8,-30,60,53,8,29,39,48,0],
		[0.82,10,12,4,13,39,16,25,62,19,12,25,22,26,0]],
	"palm":[
		[0.20,8,-28,-4,-21,99,11,42,47,11,27,48,24,27,0],
		[0.34,12,-13,-3,1,87,9,34,51,8,21,40,23,20,0],
		[0.458333,16,22,0,99,5,10,-14,85,10,9,30,41,40,0],
		[0.56,18,25,3,101,6,9,-18,86,9,6,26,39,41,0],
		[0.78,6,5,0,26,79,10,22,75,9,19,29,23,30,0]],
	"draw":[
		[0.17,6,-16,0,48,53,10,66,21,14,20,34,27,31,0],
		[0.33,3,-30,-4,21,99,53,90,6,19,19,34,27,32,0],
		[0.458333,2,-31,-4,18,102,63,91,4,21,19,34,27,32,0],
		[0.56,-4,-34,-7,-20,77,59,99,4,23,21,34,24,30,0],
		[0.76,4,-14,-2,-16,53,18,65,9,11,12,25,16,21,0]],
	"cast":[
		[0.18,-6,-31,-9,-14,90,42,53,41,18,26,46,24,26,0],
		[0.32,-10,-13,-6,35,99,27,62,40,19,22,38,24,27,0],
		[0.458333,11,21,6,96,13,11,39,21,27,7,24,32,36,0],
		[0.62,15,25,8,100,9,15,18,28,32,9,25,34,38,0],
		[0.82,3,5,1,41,26,19,6,19,18,10,14,10,14,0]],
	"reap":[
		[0.24,-11,-43,7,19,40,66,42,91,16,20,39,22,31,0],
		[0.36,-5,-12,3,54,34,52,80,44,10,12,24,24,26,0],
		[0.458333,9,17,-6,85,21,24,100,7,11,7,18,21,24,0],
		[0.70,11,38,-10,106,17,5,54,48,25,12,31,33,40,0]],
	"invoke":[
		[0.18,21,0,0,8,78,21,8,78,21,41,72,37,72,0],
		[0.40,-8,-9,-6,115,23,31,94,28,36,17,25,14,22,0.03],
		[0.56,-12,0,0,131,9,22,131,9,22,4,7,6,8,0.055],
		[0.75,0,9,2,81,14,52,65,18,48,17,31,18,34,0]],
	"ward":[
		[0.23,9,-14,-7,8,91,14,24,87,17,22,40,28,43,0],
		[0.46,16,-24,-3,33,78,13,61,61,12,21,50,42,56,0],
		[0.72,11,-17,-2,34,76,15,67,51,20,18,42,35,44,0]],
	"channel":[
		[0.25,9,15,2,74,27,13,58,31,16,12,32,29,37,0],
		[0.51,12,22,5,99,9,11,79,23,19,9,30,31,38,0],
		[0.82,9,15,2,74,27,13,58,31,16,12,32,29,37,0]],
	"lunge":[
		[0.16,23,-23,-7,-32,63,13,16,74,18,36,66,51,78,0],
		[0.42,44,15,12,71,31,12,-26,26,21,-20,36,70,61,0.10],
		[0.65,34,22,4,44,36,21,-39,36,19,1,72,57,29,0.045],
		[0.81,25,6,1,16,39,31,6,41,38,25,71,47,75,0]],
	"slip":[
		[0.16,18,8,9,19,64,28,-18,37,41,38,80,36,73,0],
		[0.38,47,-34,-32,-36,47,34,70,28,21,61,68,-12,61,0.075],
		[0.61,52,-46,-40,-49,21,48,56,23,18,72,37,9,70,0.065],
		[0.82,29,-18,-17,-21,29,30,16,47,42,59,84,19,63,0]],
	"flinch":[
		[0.22,-12,-17,-9,18,47,26,11,38,18,22,37,12,29,0],
		[0.60,8,7,3,2,42,14,14,36,12,14,27,18,35,0]]
}

const SKILLS := {
	"lunge":["dash","charge","leap","recall","e_blink","blink"],
	"ward":["shield","heal","absorb","ward","haste","buff","ult_holy","self"],
	"invoke":["zone","rain","storm","totem","turret","e_summon","summon","e_meteor","meteor","ult_cata","ult_plague","overload","e_blackhole","blackhole"],
	"cast":["proj","fan","single","beam","mark","contagio","drain","e_barrage","e_chain","ult_deadly"],
	"reap":["orbit","e_ring","spiral","pulse","frostnova","aoe","circle"],
	"slash":["blades","boomer","ult_shadow","arc"],
	"palm":["ult_thousand"],"smash":["ult_titan"]
}

static func cast(cls: String, kind: String, sustained: bool = false) -> String:
	if sustained:
		return "channel"
	if cls == "cazador" and kind in ["proj","fan","aoe","arc","e_barrage","ult_deadly"]:
		return "draw"
	if cls == "monje" and kind in ["arc","aoe","pulse"]:
		return "palm"
	if cls in ["guerrero","paladín"] and kind in ["aoe","circle"]:
		return "smash"
	for take in SKILLS:
		if kind in SKILLS[take]:
			return take
	return "cast"

static func gait(cls: String, running: bool) -> Array:
	var agile := cls in ["asesino","monje","cazador"]
	var lean := (19 if running else 6) + (4 if agile else 0)
	var amplitude := (51.0 if running else 34.0) * (1.05 if agile else 1.0)
	var frames := []
	for i in 16:
		var phase := TAU * i / 16.0
		var step := cos(phase)
		var carry := sin(phase)
		var flex := 18.0 if running else 11.0
		var fold := 78.0 if running else 45.0
		var knee_r := flex + fold * pow(maxf(0,-carry),2)
		var knee_l := flex + fold * pow(maxf(0,carry),2)
		var swing := (42 if running else 24) * step
		var elbow := 56 if running else 24
		var lift := .075 * step*step if running else 0.0
		frames.append([i/16.0,lean+cos(phase*2)*2,-10*step,4*carry,
			-7-swing,elbow-10*step,12,-7+swing,elbow+10*step,12,
			amplitude*step+knee_r*.43,knee_r,-amplitude*step+knee_l*.43,knee_l,lift])
	return frames

static func keys(cls: String, take: String) -> Array:
	var frames: Array
	match take:
		"walk","run": frames = gait(cls,take=="run")
		"idle":
			frames = [REST,[.26,1,-3,-1,-7,23,11,-3,22,11,4,7,2,6,.012],
				[.51,2,-2,0,-6,22,10,-5,20,10,6,9,4,9,.006],
				[.78,4,2,1,-4,19,9,-4,18,9,7,11,4,11,0]]
		_:
			frames = [TAKES.channel[0] if take=="channel" else REST]
			frames.append_array(TAKES[take])
	var first: Array = frames[0].duplicate()
	first[0] = 0.0
	frames[0] = first
	var last := first.duplicate()
	last[0] = 1.0
	frames.append(last)
	return frames
