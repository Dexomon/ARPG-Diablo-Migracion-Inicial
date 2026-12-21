extends SceneTree
const Catalog=preload("res://scripts/integration/settlement/transit_catalog.gd")
const Ref=preload("res://scripts/progression/reference.gd")
var a
var n:=0
var fails:=0
func check(ok:bool,label:String)->void:
 n+=1
 if not ok:
  fails+=1
  push_error("FAIL "+label)
 else:print("PASS "+label)
func _initialize()->void:run.call_deferred()
func go(id:String)->bool:
 var model:Dictionary=a.waypoint_panel.network._model
 return a._network_request({"revision":model.revision,"id":id}).ok
func open()->bool:
 if a.in_refuge:
  a.player.global_position=a.waypoint_node.global_position+Vector3.UP*.1
  return a._interact()
 if is_instance_valid(a._village):
  a.player.global_position=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.1)
  return a._interact_village_stone()
 return false
func clear()->void:
 for mob in get_nodes_in_group("enemies"):
  if mob.get_parent()==a._zone:
   mob.set_physics_process(false)
   if mob.global_position.distance_to(a.player.global_position)<14.0:mob.global_position+=Vector3(150,0,150)
 for row in a._region_spawn_pending:
  if row.pos.distance_to(a.player.global_position)<14.:row.pos+=Vector3(150,0,150)
func run()->void:
 a=load("res://scenes/refuge_start.tscn").instantiate()
 root.add_child(a)
 current_scene=a
 await physics_frame
 var xp:float=0.
 for level in range(1,70):xp+=float(Ref.required("level",level))
 # Seed a legal level through the real progression API, not Admin.
 check(not a.player.progression.grant("qa/high-level",xp).is_empty() and a.inventory.level==70 and not a._admin_active,"normal level 70 fixture")
 for act in range(1,5):
  var field:="f"+str(act)
  a.player.global_position=a.RefugeView.LOCATIONS.world+Vector3.UP*.1
  check(a._start_region(field,714),"normal field "+field)
  if a.region_journey==null:quit(1);return
  await physics_frame
  a.player.global_position=a._village_sign.global_position+Vector3.UP*.1
  clear()
  check(a._enter_village(),"normal walk into "+field)
  if not is_instance_valid(a._village):quit(1);return
  check(open(),"normal activate "+field)
  check(go(Catalog.hub(act)) and a._refuge_act==act,"normal village to regional refuge "+str(act))
  check(open(),"normal regional refuge stone "+str(act))
  check(go("village/"+field),"normal refuge to discovered village "+field)
  check(open(),"normal village stone "+field)
  check(go("town") and a._refuge_act==0,"normal return to Lúvara "+str(act))
 check(a.profile_store.candidates()[0].profile.settlementTransit.size()==8,"normal discoveries and four regional hubs persisted")
 print("HIGH_NORMAL ",n-fails,"/",n)
 a.queue_free()
 await process_frame
 quit(1 if fails else 0)
