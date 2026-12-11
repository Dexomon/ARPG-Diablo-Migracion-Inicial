extends RefCounted
## Display adapter. No quote, receipt, inventory or comparison calculations.
const Trade=preload("res://scripts/merchant_core/trade.gd")
const SLOT_IDS=["","arma","casco","pecho","guantes","botas","anillo","amuleto"]
const SLOT_LABELS=["Todos","Armas","Cascos","Armaduras","Guantes","Botas","Anillos","Amuletos"]
const MAX_OFFERS=512
const MAX_METRICS=8
static func _text(v:Variant,cap:int=180)->bool:
	return v is String and not v.strip_edges().is_empty() and v.length()<=cap and not v.contains("\n")
static func _number(v:Variant)->bool:
	return (v is int or v is float) and is_finite(float(v))
static func filter_offers(model:Dictionary,action:String,slot:String="",query:String="")->Dictionary:
	if not model.get("offers") is Array or model.offers.size()>MAX_OFFERS or action not in Trade.ACTIONS or slot not in SLOT_IDS or query.length()>128: return {}
	if not Trade.valid(model): return {}
	var rows:Array[Dictionary]=[]
	var counts:Dictionary={}
	for key in SLOT_IDS: counts[key]=0
	for row in model.offers:
		if row.action!=action: continue
		if row.slot not in SLOT_IDS or row.slot=="": return {}
		if not _text(row.name,240) or not _text(row.id,128): return {}
		counts[""]+=1
		counts[row.slot]+=1
		if not slot.is_empty() and row.slot!=slot: continue
		if not query.strip_edges().is_empty() and not query.to_lower() in (row.name+" "+row.slot).to_lower(): continue
		rows.append({"id":row.id,"itemId":row.itemId,"name":row.name,"slot":row.slot,"price":row.price,"stock":row.stock,"protected":row.protected,"description":str(row.get("description","")).left(400)})
	return {"rows":rows,"counts":counts,"currency":model.currency,"revision":model.revision,"fixture":model.fixture}
static func comparison(result:Dictionary)->Dictionary:
	# A #199 provides current, available, reason, metrics[{name,old,new}].
	# Only format the supplied values and direction; no build/stat formula.
	if not result.get("available") is bool: return {}
	if not result.available:
		return {"available":false,"reason":str(result.get("reason","Comparación no disponible")).left(200),"rows":[]}
	var raw:Variant=result.get("metrics")
	if not raw is Array or raw.is_empty() or raw.size()>MAX_METRICS: return {}
	var out:Array[Dictionary]=[]
	var names:Dictionary={}
	for metric in raw:
		if not metric is Dictionary or not _text(metric.get("name"),80) or not _number(metric.get("old")) or not _number(metric.get("new")) or names.has(metric.name): return {}
		names[metric.name]=true
		var old:=float(metric.old)
		var next:=float(metric.new)
		var delta:=next-old
		if not is_finite(delta): return {}
		var direction:="up" if delta>.00001 else ("down" if delta<-.00001 else "equal")
		out.append({"name":metric.name,"oldText":"%.2f"%old,"newText":"%.2f"%next,"changeText":"%+.2f"%delta,"direction":direction})
	return {"available":true,"current":str(result.get("current","Sin referencia")).left(160),"rows":out}
static func bag_capacity(used:int,capacity:int)->Dictionary:
	if capacity<1 or capacity>512 or used<0 or used>capacity: return {}
	return {"used":used,"capacity":capacity,"free":capacity-used,"text":"Mochila · %d / %d"%[used,capacity]}
static func socket_targets(rows:Array)->Dictionary:
	if rows.size()>128: return {}
	var seen:Dictionary={}
	var equipped:Array[Dictionary]=[]
	var bag:Array[Dictionary]=[]
	for row in rows:
		# Normalized from A's confirmed target DTO, never infer equipped from slot.
		if not row is Dictionary or not _text(row.get("id"),128) or seen.has(row.id) or not _text(row.get("name"),240) or not row.get("equipped") is bool or row.get("slot") not in SLOT_IDS or row.slot=="" or not row.get("socketCount") is int or row.socketCount<0 or row.socketCount>3: return {}
		seen[row.id]=true
		var copy:Dictionary=row.duplicate(true)
		copy["locationLabel"]="EQUIPADO" if row.equipped else "MOCHILA"
		if row.equipped: equipped.append(copy)
		else: bag.append(copy)
	return {"equipped":equipped,"bag":bag}
