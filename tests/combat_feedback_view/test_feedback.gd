extends SceneTree
const V=preload("res://scripts/combat_feedback_view/feedback_view.gd")
const M=preload("res://scripts/combat_feedback_view/skill_visual_map.gd")
const C=preload("res://scripts/combat_feedback_view/clip_adapter.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func event(id:String,kind:String,time:int)->Dictionary:
	return {"id":id,"kind":kind,"nowMs":time,"position":Vector3.ZERO,"direction":Vector3.FORWARD,"durationMs":300,"element":"fire"}
func find_player(node:Node)->AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found:=find_player(child)
		if found!=null: return found
	return null
func _initialize()->void: call_deferred("run")
func run()->void:
	var v:=V.new()
	root.add_child(v)
	var n:=0
	for cls in M.CLASSES:
		var skills:=M.Catalog.list_for_class(cls)
		check(skills.size()==20,cls)
		for skill in skills:
			for rune in range(-1,5):
				var plan:=M.describe(skill.id,rune)
				check(not plan.is_empty(),skill.id+"/"+str(rune))
				if plan.is_empty(): continue
				for op in plan.operations: check(op.family in V.KINDS,op.kind)
				n+=1
	check(n==840,"all catalog")
	for k in V.KINDS:
		check(v._meshes[k].get_surface_count()==1,k)
		check(v.consume(event(k,k,0)),k)
	check(v.inspection().active==V.KINDS.size(),"active")
	check(v.inspection().pooledNodes==96,"pool")
	check(not v.consume(event("melee","melee",0)),"duplicate")
	check(v.cancel("melee",1),"cancel")
	check(not v.cancel("melee",1),"cancel repeat")
	check(not v.consume(event("late","area",0)),"stale")
	var bad:=event("bad","area",2)
	bad.radius=NAN
	check(not v.consume(bad),"nonfinite")
	bad.radius=1
	bad.actor=42
	check(not v.consume(bad),"invalid actor")
	bad.erase("actor")
	bad.direction=Vector3.ZERO
	check(not v.consume(bad),"zero direction")
	check(v.configure({"paused":true}),"pause")
	check(not v.advance(20),"frozen clock")
	check(not v.consume(event("paused","area",1)),"paused consume")
	check(not v.consume(event("future","area",2)) and v.inspection().clock==1,"paused future")
	check(v.configure({"paused":false,"reducedMotion":true,"maxEffects":2}),"configure")
	check(v.inspection().active==2 and v.inspection().shakeHint==0,"reduce")
	v.clear()
	for i in range(2): check(v.consume(event("cap"+str(i),"melee",0)),"cap start")
	check(v.consume(event("warn","boss_warning",0)),"priority")
	check(v.inspection().active==2 and "warn" in v.inspection().ids,"preempt")
	check(not v.consume(event("overflow","melee",0)),"drop")
	check(v.advance(301) and v.inspection().active==0,"expiry")
	v.clear()
	check(v.inspection().seen==0 and v.inspection().pooledNodes==96,"cleanup")
	var ap:=AnimationPlayer.new()
	var lib:=AnimationLibrary.new()
	lib.add_animation("warrior_attack",Animation.new())
	lib.add_animation("walk",Animation.new())
	ap.add_animation_library("",lib)
	root.add_child(ap)
	check(C.resolve(ap,"melee")=="warrior_attack","clip lookup")
	check(C.resolve(ap,"dash")=="walk","walk fallback")
	check(C.resolve(ap,"critical")=="" and not C.present(ap,"critical"),"missing clip honest")
	check(C.present(ap,"melee"),"play")
	ap.queue_free()
	for cls in M.CLASSES:
		var packed=load("res://assets/edran_creatures/class-"+cls+".gltf")
		check(packed is PackedScene,cls+" real model")
		if not packed is PackedScene: continue
		var model:Node=packed.instantiate()
		root.add_child(model)
		var player:=find_player(model)
		check(player!=null,cls+" rig")
		if player!=null:
			check(not C.resolve(player,"melee").is_empty(),cls+" attack")
			check(not C.resolve(player,"dash").is_empty(),cls+" dodge")
			check(not C.resolve(player,"death").is_empty(),cls+" defeat")
			check(C.resolve(player,"impact").is_empty(),cls+" no fake hit")
		model.queue_free()
	v.queue_free()
	await process_frame
	print("FEEDBACK ",checks-failures,"/",checks)
	quit(1 if failures else 0)
