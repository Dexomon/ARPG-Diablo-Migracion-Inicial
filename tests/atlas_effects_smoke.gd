extends SceneTree
const Authority=preload("res://scripts/integration/passive_authority.gd")
const Effects=preload("res://scripts/integration/atlas_effects.gd")
const Design=preload("res://scripts/passive_design_core/passive_design.gd")
const Progress=preload("res://scripts/progression/progression.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Loot=preload("res://scripts/integration/loot_bridge.gd")
const Equipment=preload("res://scripts/integration/equipment_stats.gd")
var failures:=0
var checks:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(label)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var bridge:=Loot.new()
	var equipment:=Equipment.new()
	if not bridge.enable() or not equipment.enable(bridge):
		push_error("Balance/Loot dependencies missing"); quit(1); return
	for cls in Classes.IDS:
		var a:=Authority.new()
		check(a.configure(cls,Progress.new()),cls+" configure")
		var state: Dictionary={"level":1,"paragonRank":0}
		var zero:=equipment.evaluate(cls,state,{})
		var adjacent: String=""
		for n in a.graph().nodes:
			if n.has("root") or n.kind=="engarce": continue
			var q:=a.quote(n.id)
			if not q.is_empty() and q.affordable and q.path.size()==1:
				adjacent=n.id
				break
		check(not adjacent.is_empty(),cls+" reachable first node")
		if adjacent.is_empty(): continue
		check(a.allocate_route(adjacent,a.snapshot().revision),cls+" allocate")
		var sources:=a.contributions()
		check(sources.size()==1 and Effects.valid_source(sources[0]),cls+" canonical source")
		if sources.size()!=1: continue
		var changed:=equipment.evaluate(cls,state,{},[],{},{},[],sources)
		check(not changed.is_empty() and changed.atlasContributions==sources,cls+" balance accepted")
		var row: Dictionary=sources[0]
		check(not changed.is_empty() and changed.raw[row.stat]>zero.raw[row.stat],cls+" actual delta")
		var forged:=sources.duplicate(true)
		forged[0].value+=1.0
		check(equipment.evaluate(cls,state,{},[],{},{},[],forged).is_empty(),cls+" forged amount rejected")
		var duplicate:=sources.duplicate(true)
		duplicate.append(sources[0])
		check(equipment.evaluate(cls,state,{},[],{},{},[],duplicate).is_empty(),cls+" duplicate rejected")
		var wire:=a.encode()
		var restored:=Authority.new()
		check(restored.configure(cls,Progress.new(),wire) and restored.contributions()==sources,cls+" restore same effects")
		check(a.toggle_plan(adjacent,a.snapshot().revision) and a.contributions()==sources,cls+" plan neutral")
		check(a.refund(adjacent,a.snapshot().revision) and a.contributions().is_empty(),cls+" refund")
	var mapped:=0
	var sockets:=0
	for proposal in Design.list_proposals():
		var info:=Effects.describe(proposal.id,{"allocated":[proposal.id],"masteries":[]})
		if proposal.kind=="engarce":
			sockets+=1
			check(info.sources.is_empty() and info.status=="jewel_pending",proposal.id)
		elif proposal.kind=="maestría":
			check(info.sources.is_empty(),proposal.id+" unchosen")
			for option in proposal.options:
				var chosen:=Effects.describe(proposal.id,{"allocated":[proposal.id],"masteries":[[proposal.id,option]]})
				check(chosen.sources.size()==1 and Effects.valid_source(chosen.sources[0]),proposal.id+" "+option)
			mapped+=1
		else:
			check(info.sources.size()==1 and Effects.valid_source(info.sources[0]),proposal.id)
			mapped+=1
	check(mapped==111 and sockets==9,"111 mapped nodes, 9 inactive sockets")
	print("ATLAS_EFFECTS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
