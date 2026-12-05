extends SceneTree
const C := preload("res://scripts/region_trace_core/catalog.gd")
const S := preload("res://scripts/region_trace_core/state.gd")
var checks:=0
var passed:=0
func check(ok: bool, label: String)->void:
	checks+=1
	if ok: passed+=1
	else: printerr("FAIL ",label)
func _initialize()->void:
	check(C.validate_catalog(),"canonical refs and effects")
	check(C.list_for_zone("c0").is_empty() and C.get_trace("unknown").is_empty(),"scope")
	var results:= {}
	for choice in ["preserve","share"]:
		var other: String="share" if choice=="preserve" else "preserve"
		var profile: String="profile-"+choice
		var state:=S.empty(profile)
		var a: Dictionary={"characterId":profile,"activeCharacterId":profile,"receipts":[]}
		var request:= {"traceId":C.ID,"choiceId":choice,"receiptId":"verified-1","revision":0}
		check(S.validate(state,a),"empty valid")
		check(S.quote(state,request,a).is_empty(),"no evidence")
		check(S.quote(state,request,{}).is_empty(),"no authority")
		check(S.project(state,a,"f0").is_empty(),"neutral")
		var receipt: Dictionary={"receiptId":"verified-1","characterId":profile,"kind":"resolvedChoice","questId":"slice-ruin-record","stepId":"resolve","choiceId":choice,"resolutionStepId":"archive" if choice=="preserve" else "board","zoneId":"i3","npcId":"mapa"}
		a.receipts.append(receipt)
		var frozen:=a.duplicate(true)
		var initial:=state.duplicate(true)
		var q:=S.quote(state,request,a)
		check(not q.is_empty() and q==S.quote(state,request,a),"deterministic quote")
		var invalid:=q.duplicate(true)
		invalid.choiceId=other
		check(S.apply(state,invalid,a).is_empty() and state==initial,"forged quote")
		invalid=q.duplicate(true)
		invalid.revision=0.0
		check(S.apply(state,invalid,a).is_empty(),"strict quote type")
		var next:=S.apply(state,q,a)
		check(S.validate(next,a) and next.revision==1 and state==initial and a==frozen,"pure commit")
		check(S.quote(next,request,a).is_empty(),"cannot quote second")
		var replay:=S.apply(next,q,a)
		check(replay==next,"idempotent replay")
		replay.choices[0].choiceId=other
		check(next.choices[0].choiceId==choice,"replay copy")
		check(S.apply(next,invalid,a).is_empty(),"invalid replay")
		var foreign:=a.duplicate(true)
		foreign.activeCharacterId="another"
		check(not S.validate(next,foreign) and S.apply(state,q,foreign).is_empty(),"profile isolation")
		var bad_receipt:=a.duplicate(true)
		bad_receipt.receipts.append(receipt)
		check(not S.validate(next,bad_receipt) and S.quote(state,request,bad_receipt).is_empty(),"duplicate evidence")
		var alternative:=receipt.duplicate(true)
		alternative.receiptId="verified-2"
		alternative.choiceId=other
		alternative.resolutionStepId="archive" if other=="preserve" else "board"
		bad_receipt=a.duplicate(true)
		bad_receipt.receipts.append(alternative)
		check(S.apply(next,q,bad_receipt).is_empty(),"conflicting authority")
		bad_receipt.receipts=[alternative]
		check(not S.validate(next,bad_receipt),"different receipt does not restore")
		for key in receipt.keys():
			var altered:=a.duplicate(true)
			altered.receipts[0][key]=42
			check(S.quote(state,request,altered).is_empty(),"receipt wrong type "+key)
			altered=a.duplicate(true)
			altered.receipts[0][key]="tampered"
			check(S.quote(state,request,altered).is_empty(),"receipt mismatch "+key)
		var parsed: Dictionary=JSON.parse_string(JSON.stringify(next))
		check(S.restore(parsed,a)==next,"JSON roundtrip")
		parsed.revision=0.5
		check(S.restore(parsed,a).is_empty(),"fractional revision")
		var corrupt:=next.duplicate(true)
		corrupt.choices[0].choiceId=other
		check(not S.validate(corrupt,a),"changed choice")
		corrupt=next.duplicate(true)
		corrupt.choices.append(corrupt.choices[0])
		check(not S.validate(corrupt,a),"duplicate state entry")
		corrupt=next.duplicate(true)
		corrupt.version="v2"
		check(S.restore(corrupt,a).is_empty(),"unsupported schema")
		corrupt=next.duplicate(true)
		corrupt.choices[0]["damageBuff"]=100
		check(not S.validate(corrupt,a),"extra field")
		corrupt=next.duplicate(true)
		corrupt.characterId="somebody"
		check(not S.validate(corrupt,a),"wrong character")
		var effect_keys: Array[String]=[]
		for zone in ["f0","r0","i3"]:
			var v:=S.project(next,a,zone)
			check(v.size()==1 and v[0].choiceId==choice and v[0].zoneId==zone,"zone projection")
			effect_keys.append(v[0].visualKey)
			v[0].description="tampered"
			check(S.project(next,a,zone)[0].description!="tampered","view copy")
			check(S.project(next,foreign,zone).is_empty(),"no profile leaks")
		check(S.project(next,a,"town").is_empty(),"no other zone")
		results[choice]=effect_keys
		check(a==frozen and state==initial,"no input mutation")
	check(results.preserve!=results.share,"distinct branch effects")
	check(S.empty("").is_empty() and S.empty("bad id").is_empty() and S.empty("x".repeat(97)).is_empty(),"bounded IDs")
	var cat:=C.get_trace(C.ID)
	cat.choices[0].effects[0].description="tampered"
	check(C.get_trace(C.ID).choices[0].effects[0].description!="tampered","catalog copy")
	print("REGION_TRACE: %d/%d"%[passed,checks])
	quit(0 if passed==checks else 1)
