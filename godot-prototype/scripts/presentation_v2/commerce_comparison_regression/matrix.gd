extends RefCounted
const Trade=preload("res://scripts/merchant_core/trade.gd")
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const ACTIONS := ["buy","sell","buyback"]
const METRICS := ["DPS básico","Vida máxima","Resistencia","Armadura"]
static func fixture() -> Dictionary:
	var offers: Array[Dictionary]=[]
	for action in ACTIONS:
		for i in range(SLOTS.size()):
			var slot: String=SLOTS[i]
			offers.append({"id":action+"/"+slot,"itemId":"fixture/"+action+"/"+slot,"name":"Pieza larga de prueba "+slot+" "+str(i),"slot":slot,"action":action,"price":20+i,"stock":1,"expiresAt":1000,"protected":action=="sell" and i==1,"description":"Descripción extensa de prueba para desplazamiento y legibilidad."})
	return {"characterId":"fixture","merchantId":"fixture-shop","currency":"oro","revision":1,"balance":100,"freeSlots":2,"fixture":true,"receipts":[],"offers":offers}
static func compare_fixture(_id:String,_revision:int)->Dictionary:
	var rows: Array[Dictionary]=[]
	for i in range(METRICS.size()):
		rows.append({"name":METRICS[i],"old":10.0 if i!=3 else 0.0,"new":[20.0,5.0,10.0,1.0][i]})
	return {"available":true,"current":"Equipo de prueba con nombre largo","metrics":rows}
static func verify_core()->Array[String]:
	var errors: Array[String]=[]
	var model:=fixture()
	for action in ACTIONS:
		for slot in [""]+SLOTS:
			for query in ["","PIEZA","inexistente"]:
				var result:=UX.filter_offers(model,action,slot,query)
				var count:=0 if query=="inexistente" else (7 if slot.is_empty() else 1)
				if result.is_empty() or result.rows.size()!=count:errors.append("filter "+action+"/"+slot+"/"+query)
	var cases: Array=[["buy/arma",0,{},{},""],["buy/arma",1000,{},{},"expired"],["buy/arma",0,{},{"stock":0},"empty"],["sell/casco",0,{},{},"protected"],["buy/arma",0,{"balance":0},{},"funds"],["buyback/arma",0,{"freeSlots":0},{},"capacity"],["sell/arma",0,{"freeSlots":0},{},""]]
	for c in cases:
		var m:=fixture()
		m.merge(c[2],true)
		for row in m.offers:
			if row.id==c[0]:row.merge(c[3],true)
		if Trade.quote(m,c[0],c[1]).get("error","")!=c[4]:errors.append("quote "+str(c))
	var compared:=UX.comparison(compare_fixture("",0))
	if compared.is_empty() or compared.rows.map(func(r):return r.direction)!=["up","down","equal","up"]:errors.append("comparison directions")
	return errors
