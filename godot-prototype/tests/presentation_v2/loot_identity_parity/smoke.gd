extends SceneTree
const Kit=preload("res://scripts/presentation_v2/loot_identity_parity/loot_parity.gd")
const Symbols=preload("res://scripts/ui/item_symbols.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var symbols:=Symbols.new()
	var failed:=0
	var entries:Array=[]
	for i in range(120):
		var base_id:="mandoble" if i%3==0 else ("casco" if i%3==1 else "anillo")
		var slot:="arma" if i%3==0 else base_id
		var identity:Dictionary={}
		if i%3==0: identity={"unique":{"id":"juramento","slot":slot}}
		elif i%3==1: identity={"set":{"setId":"astros","slot":slot}}
		entries.append({"confirmed":true,"id":"fixture/"+str(i),"baseId":base_id,"slot":slot,"rarity":"legendario","quality":"ordinaria","state":"available","displayName":"Etiqueta fixture "+str(i),"position":Vector3(i%12,0,floori(float(i)/12)),"identity":identity})
	var snap:={"confirmed":true,"visitId":"fixture","revision":1,"viewOrigin":Vector3.ZERO,"entries":entries}
	var result:=kit.plan(snap)
	if result.is_empty() or result.visible!=120 or result.budgetOmitted!=0: failed+=1
	else:
		for i in range(result.rows.size()):
			var r:Dictionary=result.rows[i]
			var expected:=symbols.item_icon(entries[i],entries[i].identity)
			if r.texture!=expected or r.label!=entries[i].displayName or r.id!=entries[i].id: failed+=1
	if not kit.plan(snap).is_empty(): failed+=1
	kit.clear(false)
	if kit.inspection().cache!=0: failed+=1
	print("LOOT_PARITY failed=",failed)
	quit(0 if failed==0 else 1)
