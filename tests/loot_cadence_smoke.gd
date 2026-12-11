extends SceneTree
const Bridge=preload("res://scripts/integration/loot_bridge.gd")
const Issuer=preload("res://scripts/integration/reward_issuer.gd")
# Simulate transient generator failure without requiring a corrupt core.
class RetryBridge:
	extends RefCounted
	var enabled:=true
	var fail:=true
	var attempts:=0
	func ready()->bool:
		return enabled
	func generate(context:Dictionary,_seed:int,_index:int)->Dictionary:
		attempts+=1
		return {} if fail else {"id":context.rewardId}

var checks:=0
var errors:=0
func check(ok:bool,name:String)->void:
	checks+=1
	if not ok:errors+=1;push_error(name)
func _initialize()->void:
	var bridge:=Bridge.new()
	if not bridge.enable():quit(1);return
	var issuer:=Issuer.new(bridge,"drop-rate",1234)
	var counts:Dictionary={}
	for pair in [["normal",100],["élite",20],["jefe",5],["minijefe",5]]:
		var source:String=pair[0]
		counts[source]=0
		for i in range(pair[1]):
			var id:String=source+"/"+str(i)
			var piece:=issuer.issue_enemy(id,source,1,"guerrero",1)
			if not piece.is_empty():
				check(bridge.valid(piece),"canonical piece")
				counts[source]+=1
			check(issuer.has_receipt(id) and issuer.issue_enemy(id,source,1,"guerrero",1).is_empty(),"event cannot replay even without drop")
	check(counts=={"normal":10,"élite":10,"jefe":5,"minijefe":5},"per-source cadence")
	check(issuer.count()==130 and issuer.piece_count()==30,"separate events and physical pieces")
	check(not issuer.issue("chest","alijo",1,"guerrero",1).is_empty(),"chest always drops")
	_check_retry()
	print("LOOT_CADENCE: ",checks-errors,"/",checks)
	quit(1 if errors else 0)

func _check_retry()->void:
	var fake:=RetryBridge.new()
	var issuer:=Issuer.new(fake,"retry",1234)
	fake.enabled=false
	check(issuer.issue_enemy("first","normal",1,"guerrero",1).is_empty(),"unavailable bridge")
	check(fake.attempts==0 and issuer.count()==0,"unavailable does not consume event")
	fake.enabled=true
	check(issuer.issue_enemy("first","normal",1,"guerrero",1).is_empty(),"transient failure")
	check(not issuer.has_receipt("first") and issuer.piece_count()==0,"failed generation has no receipt")
	fake.fail=false
	check(not issuer.issue_enemy("first","normal",1,"guerrero",1).is_empty(),"retry retains first drop")
	check(issuer.has_receipt("first") and issuer.piece_count()==1,"retry acknowledged once")
	check(issuer.issue_enemy("first","normal",1,"guerrero",1).is_empty(),"successful retry cannot replay")
	for i in range(1,10):
		var id:="normal/"+str(i)
		check(issuer.issue_enemy(id,"normal",1,"guerrero",1).is_empty() and issuer.has_receipt(id),"skipped defeat has receipt")
		check(issuer.issue_enemy(id,"normal",1,"guerrero",1).is_empty(),"skipped defeat cannot replay")
	fake.fail=true
	check(issuer.issue_enemy("normal/10","normal",1,"guerrero",1).is_empty(),"second scheduled drop can fail")
	check(not issuer.has_receipt("normal/10"),"second failure stays retryable")
	fake.fail=false
	check(not issuer.issue_enemy("normal/10","normal",1,"guerrero",1).is_empty(),"second scheduled drop retained")
	check(issuer.count()==11 and issuer.piece_count()==2 and fake.attempts==4,"retry does not shift cadence")
	check(not issuer.issue_enemy("elite/0","élite",1,"guerrero",1).is_empty(),"elite cadence independent")
