extends SceneTree
const F = preload("res://scripts/world_v2/layout/forest_layout.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
var checks:=0
var failures:=0
func check(ok: bool,label: String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func pos(row: Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)
func floor_at(m: Dictionary,p: Vector2i)->bool:
	return p.x>=0 and p.y>=0 and p.x<m.width and p.y<m.height and m.tiles[p.y][p.x]==0
func reserve(blocked: Dictionary,p: Vector2i,r: int)->void:
	for y in range(-r,r+1):
		for x in range(-r,r+1):
			if absi(x)+absi(y)<=r:
				blocked[p+Vector2i(x,y)]=true
func _initialize()->void:
	for id in ["f0","c0","h0","r0","m0","s0","l0"]:
		var coverage: Dictionary={}
		for seed in range(100):
			var m:=F.generate(id,seed,1+seed%14,seed%4)
			check(not m.is_empty(),"generation "+id)
			if m.is_empty():
				continue
			check(F.validate(m),"determinism "+id)
			var start:=pos(m.entrance)
			var seen: Dictionary={start:true}
			var q: Array[Vector2i]=[start]
			var cursor:=0
			while cursor<q.size():
				var p:=q[cursor]
				cursor+=1
				for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
					var n: Vector2i=p+d
					if floor_at(m,n) and not seen.has(n):
						seen[n]=true
						q.append(n)
			check(seen.size()==m.metrics.floorCount,"connectivity")
			check(m.gates.size()==World.neighbors(id).size(),"gate count")
			var blocked: Dictionary={}
			var occupied: Dictionary={start:true}
			reserve(blocked,start,3)
			for gate in m.gates:
				var p:=pos(gate)
				check(floor_at(m,p) and not occupied.has(p),"gate floor")
				occupied[p]=true
				reserve(blocked,p,3)
				check(gate.returnGateId==World.gate(gate.toZone,id).id,"reciprocal")
			for route in m.routes:
				for i in range(route.points.size()):
					var p:=pos(route.points[i])
					check(floor_at(m,p),"route floor")
					if i>0:
						check((p-pos(route.points[i-1])).length_squared()==1,"route step")
					reserve(blocked,p,1)
			var markers: Array=m.sites+[m.waypoint]
			if id=="l0":
				markers.append(m.guardian)
			for row in markers:
				var p:=pos(row)
				check(floor_at(m,p) and not occupied.has(p),"marker")
				occupied[p]=true
				reserve(blocked,p,3 if row.has("creatureId") else 1 if row.has("siteId") else 2)
			var count:=0
			var profiles: Dictionary={}
			for profile in ["normal","frágil","resistente"]:
				var ids: Array[String]=[]
				for v in Ecology.roster(id,profile):
					ids.append(v.creatureId)
				profiles[profile]=ids
			for pack in m.packs:
				check(pack.members.size()>=6 and pack.members.size()<=15,"pack size")
				var local: Dictionary={}
				for member in pack.members:
					var p:=pos(member)
					check(floor_at(m,p) and not occupied.has(p) and not blocked.has(p),"space")
					occupied[p]=true
					local[member.familyKey]=true
					coverage[member.familyKey]=true
					check(member.creatureId in profiles[member.archetype] and member.level==m.level,"profile")
					count+=1
				check(local.size()>=3,"diversity")
			check(count==m.metrics.memberCount and count<=m.metrics.target and count>0,"density")
		var all: Dictionary={}
		for profile in ["normal","frágil","resistente"]:
			for v in Ecology.roster(id,profile):
				all[v.familyKey]=true
		check(all.size()==coverage.size(),"coverage")
	check(F.generate("f1",0,1,0).is_empty(),"no future act")
	check(F.generate("f0",-1,1,0).is_empty(),"seed")
	print("FOREST_LAYOUT ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
