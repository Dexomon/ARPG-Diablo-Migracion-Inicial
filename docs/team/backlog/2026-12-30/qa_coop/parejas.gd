extends SceneTree
const B=preload("res://scripts/coop/battle.gd")
func _initialize(): run.call_deferred()
func run():
	var pairs=[]
	var args=OS.get_cmdline_user_args()
	for x in 7:
		for y in range(x,7): pairs.append([x,y])
	for index in pairs.size():
		if args.size()>=2 and index%int(args[1])!=int(args[0]):continue
		var cls=pairs[index][0]
		var other=pairs[index][1]
		var revives=0
		var last_used=false
		var b=B.new()
		root.add_child(b)
		b.start(true,cls,other)
		var tick=0
		for i in 3600:
			await physics_frame
			var cmds=[]
			for p in b.heroes:
				var near=1000.
				var dir=Vector3.FORWARD
				for actor in b.foes:
					if not is_instance_valid(actor) or not actor.health.alive():continue
					var d=actor.position-p.position
					if d.length()<near:
						dir=d.normalized()
						near=d.length()
				var axes=Vector2(dir.x,dir.z) if near>1.65 and near<100 else Vector2.ZERO
				var flags=1 if near<1.85 else 0
				if near<2.1:
					if p.abilities.remaining(p.skill_ids[0])==0:flags|=4
					elif p.abilities.remaining(p.skill_ids[1])==0:flags|=8
				var imminent=9.
				for e in b.foes:
					if is_instance_valid(e) and e.health.alive() and e.state==e.State.WINDUP and B.Attacks.contains(e.attack_plan,p.position):
						if e.target==p or e.attack_spec.shape!="disk":imminent=min(imminent,e.timer)
				if imminent<.56 and p.stamina>=25:flags=16 if imminent<.18 else 0
				if p.health.current<=65:flags|=32
				var ally=b.heroes[1] if p==b.heroes[0] else b.heroes[0]
				if not args.has("skip") and not ally.health.alive() and p.health.alive() and not b.rescue_used and imminent>0.4 and b.can_help(p,ally):
					flags=B.Fighter.HELP
					axes=Vector2.ZERO
				cmds.append(B.Fighter.command(axes,dir,flags))
			b.step_host(1./60,cmds[0],cmds[1])
			if b.rescue_used and not last_used:revives+=1
			last_used=b.rescue_used
			if not B.valid(b.world()):
				push_error("invalid world")
				quit(2)
				return

			tick=i
			if b.result!=0:break
		print("PAIR ",cls," ",other," ",b.result," ",b.wave+1," ",tick," ",revives)
		b.free()
		await process_frame
	quit()
