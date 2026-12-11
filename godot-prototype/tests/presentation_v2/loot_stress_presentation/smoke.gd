extends SceneTree
const Kit=preload("res://scripts/presentation_v2/loot_stress_presentation/stress_view.gd")
const Old=preload("res://scripts/presentation_v2/loot_identity_parity/loot_parity.gd")
func _initialize()->void:
	for size in [20,60,120]:
		var k:=Kit.new()
		var old:=Old.new()
		var rows:Array[Dictionary]=[]
		for i in range(size):
			rows.append({"confirmed":true,"id":"fixture/"+str(i),"baseId":"casco","slot":"casco","rarity":"legendario","quality":"ordinaria","state":"collected" if i%11==0 else ("focused" if i%7==0 else "available"),"displayName":"Nombre de prueba "+str(i),"position":Vector3(i%36,0,0),"identity":{"unique":{"id":"unknown-fixture","slot":"casco"}} if i%13==0 else {}})
		for rev in range(3):
			var s:={"confirmed":true,"visitId":"fixture","revision":rev,"viewOrigin":Vector3(rev*3,0,0),"entries":rows}
			var p:=k.plan(s)
			var q:=old.plan(s)
			assert(not p.is_empty() and not q.is_empty())
			assert(p.visible==q.visible and p.far==q.far and p.collected==q.collected)
			assert(p.visible+p.far+p.collected==size and p.budgetOmitted==0)
			assert(p.describeCalls==p.visible and p.priorityIds.size()==p.visible)
			for j in range(p.rows.size()):
				assert(p.rows[j].id==q.rows[j].id and p.rows[j].label==q.rows[j].label)
				assert(p.rows[j].artKey==q.rows[j].artKey)
		assert(k.plan({"confirmed":true,"visitId":"fixture","revision":3,"viewOrigin":Vector3.ZERO,"entries":[rows[0],rows[0]]}).is_empty())
		k.clear(false)
		assert(k.inspection().visible==0 and k.inspection().cache==0)
	quit()
