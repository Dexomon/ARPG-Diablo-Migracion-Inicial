extends SceneTree
const Q=preload("res://scripts/presentation_v2/v2_live_contract_panel_qa/qa.gd")
func _initialize()->void:
	var offers:Array=[]
	for i in range(5):offers.append({"id":str(i),"goal":3,"target":"élite","kind":"elite"})
	var s={"version":"edran-contract-board-1","boardId":"b","offers":offers,"active":[{"id":"0","progress":3}],"claimed":[]}
	var p:=Q.project(s,true)
	assert(p.rows.size()==5 and p.rows[0].text=="Completado" and p.rows[0].disabled and not p.rows[1].disabled)
	assert(Q.project(s,false).rows.all(func(r):return r.disabled))
	s.active.append({"id":"0","progress":1})
	assert(Q.project(s,true).is_empty())
	quit()
