extends SceneTree
const P:=preload("res://scripts/sector_core/planner.gd")
const R:=preload("res://scripts/region_core/region_catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
var checks:=0
var fails:=0
var times:Array[int]=[]
var loads:=0
var unloads:=0
var warm:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok: fails+=1;printerr("FAIL ",msg)
func _initialize()->void: call_deferred("run")
func sid(x:int,y:int)->String:
	return "sector/%d/%d"%[x/12,y/12]
func options(l:Dictionary,rows:Array)->Dictionary:
	var costs:Dictionary={}
	for s in rows: costs[s.id]=5+s.floorCells/16
	return {"tileSize":9 if l.zoneId.begins_with("f") else 6,"cameraCell":l.entrance.duplicate(true),"loadRadius":1,"unloadRadius":2,"maxInstances":190,"maxOperations":3,"instanceCosts":costs}
func path(l:Dictionary,target:Vector2i)->Array[Vector2i]:
	var start:=Vector2i(l.entrance.x,l.entrance.y)
	var parents:Dictionary={start:start}
	var q:Array[Vector2i]=[start]
	var head:=0
	while head<q.size() and not parents.has(target):
		var p:=q[head];head+=1
		for d in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
			var n:Vector2i=p+d
			if l.tiles[n.y][n.x]==0 and not parents.has(n):
				parents[n]=p;q.append(n)
	var result:Array[Vector2i]=[target]
	while result[-1]!=start: result.append(parents[result[-1]])
	result.reverse()
	return result
func apply_check(r:Dictionary,prev:Dictionary,o:Dictionary,l:Dictionary,cell:Dictionary)->void:
	check(not r.is_empty(),"valid plan")
	if r.is_empty(): return
	check(r.operations.size()<=o.maxOperations,"op budget")
	check(r.instanceCount<=o.maxInstances,"instance budget")
	var have:Array=prev.get("loaded",[]).duplicate()
	var cost:=0
	for id in have: cost+=o.instanceCosts[id]
	var essential:Dictionary={sid(cell.x,cell.y):true}
	var sx:int=cell.x/12;var sy:int=cell.y/12
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var p:Vector2i=Vector2i(sx,sy)+d
		var id:="sector/%d/%d"%[p.x,p.y]
		if o.instanceCosts.has(id): essential[id]=true
	for gate in l.gates: essential[sid(gate.x,gate.y)]=true
	check(r.essential.size()==essential.size() and r.playerSector==sid(cell.x,cell.y),"essential coverage")
	for id in essential: check(id in r.essential,"essential key")
	var touched:Dictionary={}
	for op in r.operations:
		check(not touched.has(op.sectorId),"unique op")
		touched[op.sectorId]=true
		check(op.instanceCost==o.instanceCosts[op.sectorId],"real cost")
		if op.kind=="load":
			check(op.sectorId not in have,"load absent")
			have.append(op.sectorId);cost+=op.instanceCost;loads+=1
		else:
			check(op.kind=="unload" and op.sectorId in have and not essential.has(op.sectorId),"never evict essential")
			have.erase(op.sectorId);cost-=op.instanceCost;unloads+=1
		check(cost>=0 and cost<=o.maxInstances,"transient cap")
	have.sort()
	check(have==r.state.loaded and cost==r.instanceCount,"projected state")
	for id in essential: check((id in r.pendingEssential)==(id not in have),"pending truth")
	if not r.pendingEssential.is_empty():
		warm+=1
		check(r.status in ["warming","essential_over_budget"],"warm status")
	else: check(r.status in ["settled","transition"],"ready status")
func run()->void:
	var maps:=0
	var steps:=0
	for region in R.list_regions():
		for seed_ in [713,4294967295]:
			var l:=G.generate(region.zoneId,seed_,region.minLevel,2)
			var rows:=P.describe(l)
			check(rows.size()<=36 and not rows.is_empty(),"sector cap")
			var cells:Dictionary={}
			for row in rows:
				check(row.width>0 and row.height>0 and row.width<=12 and row.height<=12 and row.x%12==0 and row.y%12==0,"dimensions")
				var floors:=0
				for y in range(row.y,row.y+row.height):
					for x in range(row.x,row.x+row.width):
						var p:=Vector2i(x,y)
						check(not cells.has(p) and x<l.width and y<l.height,"partition")
						cells[p]=true;floors+=int(l.tiles[y][x]==0)
				check(floors==row.floorCells,"floor count")
			check(cells.size()==l.width*l.height,"full coverage")
			var o:=options(l,rows)
			var before:=l.duplicate(true)
			var prev:Dictionary={}
			var far:Dictionary=l.gates[0]
			for g in l.gates:
				if absi(g.x-l.entrance.x)+absi(g.y-l.entrance.y)>absi(far.x-l.entrance.x)+absi(far.y-l.entrance.y): far=g
			var route:=path(l,Vector2i(far.x,far.y))
			var back:=route.duplicate();back.reverse();route.append_array(back)
			# Sample 24 points per trajectory, then hold and settle.
			maps+=1
			for tick in range(24):
				var q:Vector2i=route[mini(route.size()-1,int(float(tick)*(route.size()-1)/23))]
				var cell:={"x":q.x,"y":q.y}
				o.cameraCell={"x":clampi(q.x+int(sin(tick*0.7)*9),0,l.width-1),"y":clampi(q.y+5,0,l.height-1)}
				var start:=Time.get_ticks_usec()
				var result:=P.plan(l,cell,prev,o)
				times.append(Time.get_ticks_usec()-start);steps+=1
				apply_check(result,prev,o,l,cell)
				if result.is_empty(): quit(1);return
				if tick==0: check(P.plan(l,cell,prev,o)==result,"deterministic")
				prev=result.state
			var at:Dictionary=l.entrance
			o.cameraCell=at
			var result:Dictionary={}
			for tick in range(24):
				result=P.plan(l,at,prev,o)
				apply_check(result,prev,o,l,at)
				prev=result.state
				if result.status=="settled": break
			check(result.status=="settled" and result.pendingEssential.is_empty(),"settles")
			check(P.plan(l,at,prev,o).operations.is_empty(),"no steady-state churn")
			check(l==before,"no mutation")
			var low:=o.duplicate(true);low.maxInstances=0
			var impossible:=P.plan(l,at,{},low)
			check(impossible.status=="essential_over_budget" and impossible.operations.is_empty() and not impossible.pendingEssential.is_empty(),"insufficient explicit")
			var bad:=prev.duplicate(true);bad.layoutKey="other"
			check(P.plan(l,at,bad,o).is_empty(),"stale")
			bad=prev.duplicate(true);bad.loaded.append(bad.loaded[0])
			check(P.plan(l,at,bad,o).is_empty(),"duplicate")
			check(P.plan(l,{"x":0,"y":0},prev,o).is_empty(),"wall player")
			var wrong:=o.duplicate(true);wrong.tileSize=1
			check(P.plan(l,at,prev,wrong).is_empty(),"scale")
			wrong=o.duplicate(true);wrong.unloadRadius=wrong.loadRadius
			check(P.plan(l,at,prev,wrong).is_empty(),"bad hysteresis")
			wrong=o.duplicate(true);wrong.instanceCosts.erase(rows[0].id)
			check(P.plan(l,at,prev,wrong).is_empty(),"cost shape")
			wrong=o.duplicate(true);wrong.maxOperations=37
			check(P.plan(l,at,prev,wrong).is_empty(),"op cap")
	check(P.plan({}, {}, {}, {}).is_empty(),"invalid layout")
	_hysteresis()
	times.sort()
	var median:=times[times.size()/2]/1000.0
	var p95:=times[ceili(times.size()*0.95)-1]/1000.0
	print("SECTOR: ",checks-fails,"/",checks," | ",maps," maps | ",steps," timed ticks | loads=",loads," unloads=",unloads," warming=",warm)
	print("SECTOR_BENCH: median=%.3f ms p95=%.3f ms (canonical validation included)"%[median,p95])
	quit(int(fails>0))
func _hysteresis()->void:
	var l:=G.generate("f0",713,1,0)
	var rows:=P.describe(l)
	var o:=options(l,rows)
	o.maxInstances=10000;o.maxOperations=36;o.loadRadius=0;o.unloadRadius=2
	var at:Dictionary={}
	var base:Dictionary={}
	var candidate:Dictionary={}
	for gate in l.gates:
		at={"x":gate.x,"y":gate.y}
		o.cameraCell=at
		base=P.plan(l,at,{},o)
		for row in rows:
			if row.id not in base.essential and maxi(absi(row.x/12-at.x/12),absi(row.y/12-at.y/12))>2:
				candidate=row;break
		if not candidate.is_empty(): break
	check(not candidate.is_empty(),"hysteresis fixture")
	if candidate.is_empty(): return
	o.cameraCell={"x":candidate.x,"y":candidate.y}
	var first:=P.plan(l,at,base.state,o)
	check(candidate.id in first.state.loaded,"camera prefetch")
	o.cameraCell={"x":candidate.x+12 if candidate.x+12<l.width else candidate.x-12,"y":candidate.y}
	var second:=P.plan(l,at,first.state,o)
	check(candidate.id in second.state.loaded,"retention")
	o.cameraCell=at
	var third:=P.plan(l,at,second.state,o)
	check(candidate.id not in third.state.loaded,"outside unload radius")
	# Cold start can warm across several explicit 1-operation ticks.
	o.maxOperations=1
	var state:Dictionary={}
	for tick in range(36):
		var result:=P.plan(l,at,state,o)
		check(result.operations.size()<=1,"single op")
		state=result.state
		if result.status=="settled": break
	var ready:=P.plan(l,at,state,o)
	check(ready.status=="settled" and ready.pendingEssential.is_empty() and ready.operations.is_empty(),"bounded bootstrap")
	var zero:=o.duplicate(true)
	zero.maxInstances=0
	for id in zero.instanceCosts: zero.instanceCosts[id]=0
	var free_plan:=P.plan(l,at,{},zero)
	check(free_plan.instanceCount==0 and free_plan.operations.size()==1,"zero cost allowed")
	var corrupt:=o.duplicate(true)
	corrupt.instanceCosts[rows[0].id]=-1
	check(P.plan(l,at,state,corrupt).is_empty(),"negative cost")
