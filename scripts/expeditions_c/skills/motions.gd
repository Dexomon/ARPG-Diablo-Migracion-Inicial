extends "res://scripts/expeditions_c/skills/figures.gd"
## Radial motifs use the actual effect radius. The middle stays open to show
## actors, hostile telegraphs and traversable ground.
func bloom(look: Dictionary, at: Vector3, radius: float, t: float, motion: String) -> void:
	var r := maxf(radius,.22)
	var n: int = look.count
	var k := 1.0-(1.0-t)*(1.0-t)
	var spin := t*TAU
	var height := minf(1.5,r*.84)
	var w := clampf(r*.038,.04,.115)
	var aim: Vector3 = look.aim
	var side := aim.cross(UP)
	for i in n:
		if used>=LIMIT: return
		var a := TAU*i/n
		var sign_x := 1.0 if i%2==0 else -1.0
		var wave := sin(a*3+spin)
		var length := .81+.17*cos(i*13.41)
		var out := radial(a)
		var edge := out.cross(UP)
		var point := at+out*r*length
		match motion:
			"fault","quake","crater":
				var old := at
				for j in range(1,5):
					var spread := r*(.26*j)*(.45+.55*k)
					var tip := at+out*spread+edge*(.095*r*sign_x*(-1 if j%2 else 1))
					stroke(old,tip,w*(1.45-j*.18),light if j<3 else ink)
					if j==3: stroke(tip,tip+(out+edge*sign_x)*r*.19,w*.6,ink)
					old=tip
				var lift := height*4*t*(1-t)
				if motion=="crater":
					stroke(point,point+UP*lift+out*.25,w*2,ink)
				elif motion=="quake":
					arc(at,r*k,a,4.8/n,w*.74,0,4)
				else:
					gem(old+UP*lift*.6,w*(2+i%2),ink)
			"glacier","prison","shards":
				var base := at+out*r*(.82 if motion=="prison" else k*length)
				var tip := base+UP*height*length*(.22+sin(t*PI))
				tip += out*r*(.28 if motion=="shards" else (-.12 if motion=="prison" else .13))
				stroke(base,tip,w*2.15,ink)
				stroke(base+edge*w,tip,w*.83,light)
				if motion=="glacier":
					stroke(at,base,w,light)
					stroke(base-out*.31,base+edge*.29,w*.57,light)
				if motion=="prison":
					stroke(base,at+radial(a+TAU/n)*r*.82,w,ink)
			"wheel","cyclone","scythes":
				var start := a+spin*(1.3 if motion=="cyclone" else .6)
				var reach := r*(.4+.6*k)
				arc(at+UP*(.18+.1*wave),reach,start,4.9/n,w*(1.7 if motion=="scythes" else 1),height*.5 if motion=="cyclone" else .08)
				if motion=="cyclone" and look.family=="guerrero":
					var blade := radial(start+4.9/n)
					figure("blade",at+blade*reach+UP*(height*.5+.18),blade.cross(UP),.51,t)
				if motion=="wheel": stroke(at+UP*.2,at+radial(start)*reach+UP*.2,w*.58,ink)
				if motion=="scythes":
					stroke(at+radial(start)*reach*.32,at+radial(start+.6)*reach+UP*.51,w,light)
			"hail","stars","rain","eclipse":
				var drop := clampf(t*1.5-.45*(i%3)*.5,0,1)
				var tip := point+(UP*2.65-aim*(.15 if motion=="stars" else 1.2))*(1-drop*drop)
				stroke(tip,tip+UP*(.6+length)-aim*.55,w,ink)
				if drop<1.0: figure(look.figure,tip,(aim-UP*2).normalized(),.33,spin)
				else: gem(point,.24*(1-t),light)
				if motion=="eclipse": arc(at+UP*1.7,r*.73,spin+a,4.8/n,w,0,4)
			"verdict","pillar","storm","meteor","cosmos":
				var end := point.lerp(at,.2 if motion=="storm" else .64)
				var high := end+UP*(1.8+length*1.55)
				if motion=="storm": fork(high,end,w*1.42,t*22+i)
				elif motion in ["meteor","cosmos"]:
					stroke(end,point+UP*height*sin(PI*t),w,ink)
					gem(point+UP*height*sin(PI*t),w*1.82,light)
					if motion=="cosmos": arc(at+UP*.5,r*k,a+spin,4.5/n,w,.65)
				else:
					stroke(end,high,w,ink)
					stroke(end,end+UP*(1-t)*2.1,w*.57,light)
					if motion=="verdict": stroke(end-edge*.32+UP*1.3,end+edge*.32+UP*1.3,w,light)
			"chain","fork","ribbon":
				var ray := at+aim*r*(.3+.7*k)+edge*.13+UP*.7
				if motion=="ribbon": stroke(at+out*.15,ray,w,light if i%2 else ink)
				else: fork(at+UP*.63,ray+side*wave*.42,w,a+t*9)
			"infall","collapse","siphon":
				var old := point
				for j in range(1,7):
					var u := j/6.0
					var curl: float = spin*u*(.25 if motion=="collapse" else 1)
					var tip := at+radial(a+curl)*r*(1-u)+UP*height*(u if motion=="siphon" else .33*u)
					stroke(old,tip,w*(.5+u),ink.lerp(light,u))
					old=tip
				gem(at+radial(a+spin*k)*r*(1-k)+UP*k*.44,w*1.36,light)
			"roots","swarm","plume","legion":
				var root := at+out*r*length*(.4+.47*k)
				var mid := root+UP*height*.51+edge*.23*sign_x
				var tip := mid+UP*height*(length-.12)+edge*.29*wave
				if motion=="swarm":
					tip=at+radial(a+spin)*r*(1-.74*k)+UP*height*(.54+.48*wave)
					var tangent := radial(a+spin).cross(UP)
					var back := tip-tangent*minf(.53,r*.34)
					for s: int in [-1,1]:
						var wing := back+UP*(.13*s+.19*sin(t*24+i))
						stroke(tip,wing,w*.91,ink)
						stroke(wing,back-tangent*.19,w*.42,light)
					if i==0: figure(look.figure,tip,tangent,minf(.39,r*.27),t)
				else:
					stroke(root,mid,w,ink)
					stroke(mid,tip,w*.74,light)
				if motion=="legion":
					figure("skull",tip,aim,.42,spin)
					for s: int in [-1,1]:
						var joint := mid+view_x*s*.31
						stroke(mid,joint,w*.87,ink)
						stroke(joint,joint+view_x*s*.13+UP*(.36+.13*wave),w*.62,light)
				else: gem(tip,w*1.84,light)
				if motion=="roots": stroke(mid,mid+edge*.37+UP*.22,w,ink)
			"shrine","bastion","gate","snare","brand","spire":
				var rot := a if motion in ["shrine","snare"] else a+spin*.34
				var base := at+radial(rot)*r*.92
				var top := base+UP*height*(.6+.28*wave)
				stroke(base,top,w,ink)
				if motion=="snare": stroke(base,at+radial(rot+2*TAU/n)*r*.92,w*.67,light)
				elif motion=="gate": stroke(top,at+UP*height*1.7,w,light)
				elif motion=="bastion":
					stroke(top,at+radial(rot+TAU/n)*r*.92+UP*height*.8,w,light)
				elif motion=="brand":
					stroke(top,at+UP*height,w*.8,light)
					if i==0: figure(look.figure,at+UP*height,aim,minf(.69,r*.46),t)
				else:
					gem(top,w*1.5,light)
					if motion=="spire": stroke(top,at+UP*height*1.3,w,ink)
			"wings","seraph","spring","lotus","crown","titan":
				var base := at+out*.16
				var rise := height*(.55+.62*length)*k
				if motion in ["wings","seraph"]:
					# Open perpendicular to the camera, even when aiming sideways.
					var u := float(i)/maxi(1,n-1)
					var fold := (.53+.47*k)*r
					for wing: int in [-1,1]:
						var lateral := view_x*wing
						var root := at+UP*.62+lateral*.13
						var joint := root+lateral*fold*(.51-.24*u)+UP*height*(.9-u*.72)*k
						var tip := root+lateral*fold*(1.1-.56*u)+UP*height*(1.14-u*1.57)*k
						stroke(root,joint,w*1.16,ink)
						stroke(joint,tip,w*1.35,light if i%2==0 else ink)
						if motion=="seraph": gem(tip,.095,light)
					if i==0 and motion=="seraph":
						arc(at+UP*1.68,r*.18,spin,TAU,w*.68,0,12)
				elif motion=="lotus":
					var tip := at+out*r*length*(.5+k*.5)+UP*rise
					for petal: int in [-1,1]:
						var joint := base+out*r*.58+edge*petal*r*.14+UP*rise*.31
						stroke(base,joint,w,ink)
						stroke(joint,tip,w,light)
				elif motion=="spring":
					arc(at+UP*height*t,r*.54,spin+a,3.8/n,w,height*.75)
				else:
					var apex := point+UP*rise
					stroke(at+out*r*.75,apex,w*(2 if motion=="titan" else 1),ink)
					stroke(apex,at+radial(a+PI/n)*r*.81+UP*.4,w,light)
			"rush","vault","herd","stampede","dragon","veil","salvo","lance","comet","roar":
				var fraction := (i+.5)/n
				var offset := (fraction-.5)*r
				var origin := at+side*offset+UP*.38
				var dest := origin+aim*r*(.3+length*k)
				match motion:
					"roar": arc(at+UP*(.22+i*.19),r*(.3+.68*k),a,4.8/n,w,.27)
					"dragon":
						var ring := at+UP*(.11+i*.15)
						var reach := r*(1-.06*i)
						arc(ring,reach,spin+a,5.2/n,w,.58)
						var forward := radial(spin+a+5.2/n)
						figure(look.figure,ring+forward*reach+UP*.58,forward.cross(UP),minf(.54,r*.25),t)
					"veil": stroke(point,point+UP*height*length+side*wave*.34,w*2.2,ink)
					"vault": stroke(origin,dest+UP*sin(PI*t)*height,w,light)
					"herd","stampede":
						figure("horn",dest,aim,.58,t)
						stroke(origin,dest,w,ink)
					_:
						if motion=="rush" and i==0:
							figure(look.figure,at+UP*.38+aim*r*k,aim,minf(.79,r*.64),t)
						if motion=="salvo": dest+=side*offset
						if motion=="lance": origin-=aim*r*.4
						if motion=="comet": dest+=UP*height*length
						stroke(origin,dest,w,ink if i%2==0 else light)
