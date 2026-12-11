extends SceneTree
const Bridge=preload("res://scripts/integration/loot_bridge.gd")
const Issuer=preload("res://scripts/integration/reward_issuer.gd")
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
	print("LOOT_CADENCE: ",checks-errors,"/",checks)
	quit(1 if errors else 0)
