extends RefCounted
## Puro. La evidencia es externa y autentificada por el propietario del runtime.
const C := preload("catalog.gd")
const Q := preload("res://scripts/slice_quest_core/catalog.gd")
const Exact := preload("res://scripts/open_world_content/planner.gd")
const QUOTE_VERSION := "edran-region-trace-quote-1"
static func _id(value: Variant) -> bool:
	if typeof(value)!=TYPE_STRING or value.is_empty() or value.length()>96: return false
	for i in range(value.length()):
		var code: int=value.unicode_at(i)
		if code<33 or code>126: return false
	return true
static func empty(character_id: String) -> Dictionary:
	if not _id(character_id): return {}
	return {"version":C.VERSION,"characterId":character_id,"revision":0,"choices":[]}
static func _authority(authority: Dictionary, character_id: String) -> bool:
	if authority.size()!=3 or typeof(authority.get("characterId"))!=TYPE_STRING or typeof(authority.get("activeCharacterId"))!=TYPE_STRING or authority.characterId!=character_id or authority.activeCharacterId!=character_id: return false
	var receipts: Variant=authority.get("receipts")
	if typeof(receipts)!=TYPE_ARRAY or receipts.size()>1: return false
	var seen:Dictionary={}
	# A supplies the verified ledger slice for this one exclusive narrative resolution.
	for receipt in receipts:
		if typeof(receipt)!=TYPE_DICTIONARY or receipt.size()!=9: return false
		for key in ["receiptId","characterId","kind","questId","stepId","choiceId","resolutionStepId","zoneId","npcId"]:
			if not _id(receipt.get(key)): return false
		if receipt.characterId!=character_id or receipt.kind!="resolvedChoice" or receipt.questId!=Q.TRACE_QUEST or receipt.stepId!=Q.TRACE_STEP or receipt.zoneId!="i3" or receipt.npcId!="mapa" or seen.has(receipt.receiptId): return false
		var choice:=C.get_choice(C.ID,receipt.choiceId)
		if choice.is_empty() or choice.resolutionStepId!=receipt.resolutionStepId: return false
		seen[receipt.receiptId]=true
	return true
static func _matches(authority: Dictionary, entry: Dictionary) -> bool:
	for receipt in authority.receipts:
		if receipt.receiptId==entry.receiptId and receipt.choiceId==entry.choiceId: return true
	return false
static func _entry(value: Variant) -> bool:
	return typeof(value)==TYPE_DICTIONARY and value.size()==3 and typeof(value.get("traceId"))==TYPE_STRING and value.traceId==C.ID and typeof(value.get("choiceId"))==TYPE_STRING and not C.get_choice(C.ID,value.choiceId).is_empty() and _id(value.get("receiptId"))
static func validate(state: Dictionary, authority: Dictionary) -> bool:
	if state.size()!=4 or typeof(state.get("version"))!=TYPE_STRING or state.version!=C.VERSION or not _id(state.get("characterId")) or typeof(state.get("revision"))!=TYPE_INT or state.revision<0 or state.revision>1 or typeof(state.get("choices"))!=TYPE_ARRAY or state.choices.size()!=state.revision or not _authority(authority,state.characterId): return false
	for entry in state.choices:
		if not _entry(entry) or not _matches(authority,entry): return false
	return true
static func _make_quote(character_id: String, entry: Dictionary) -> Dictionary:
	return {"version":QUOTE_VERSION,"characterId":character_id,"revision":0,"traceId":entry.traceId,"choiceId":entry.choiceId,"receiptId":entry.receiptId}
static func quote(state: Dictionary, request: Dictionary, authority: Dictionary) -> Dictionary:
	if not validate(state,authority) or state.revision!=0 or request.size()!=4 or typeof(request.get("revision"))!=TYPE_INT or request.revision!=state.revision: return {}
	var entry:Dictionary={"traceId":request.get("traceId"),"choiceId":request.get("choiceId"),"receiptId":request.get("receiptId")}
	if not _entry(entry) or not _matches(authority,entry): return {}
	return _make_quote(state.characterId,entry)
static func apply(state: Dictionary, proposed: Dictionary, authority: Dictionary) -> Dictionary:
	if not validate(state,authority): return {}
	if state.revision==1:
		# Exact replay is idempotent but returns a defensive copy, never a new commit.
		if Exact.exact(proposed,_make_quote(state.characterId,state.choices[0])): return state.duplicate(true)
		return {}
	var request := {"traceId":proposed.get("traceId"),"choiceId":proposed.get("choiceId"),"receiptId":proposed.get("receiptId"),"revision":proposed.get("revision")}
	var fresh:=quote(state,request,authority)
	if fresh.is_empty() or not Exact.exact(proposed,fresh): return {}
	var next:=state.duplicate(true)
	next.choices.append({"traceId":fresh.traceId,"choiceId":fresh.choiceId,"receiptId":fresh.receiptId})
	next.revision=1
	return next
static func restore(raw: Dictionary, authority: Dictionary) -> Dictionary:
	# Do not deep-copy arbitrary unvalidated input; only normalize bounded versioned data.
	if raw.size()!=4 or typeof(raw.get("revision")) not in [TYPE_FLOAT,TYPE_INT]: return {}
	var revision: float=raw.revision
	if not is_finite(revision) or revision not in [0.0,1.0]: return {}
	var candidate:=raw.duplicate(false)
	candidate.revision=int(revision)
	if not validate(candidate,authority): return {}
	return candidate.duplicate(true)
static func project(state: Dictionary, authority: Dictionary, zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if not validate(state,authority) or state.revision==0: return out
	var entry: Dictionary=state.choices[0]
	var choice:=C.get_choice(entry.traceId,entry.choiceId)
	for effect in choice.effects:
		if effect.zoneId!=zone_id: continue
		var row: Dictionary=effect.duplicate(true)
		row["traceId"]=entry.traceId
		row["choiceId"]=entry.choiceId
		out.append(row)
	return out
