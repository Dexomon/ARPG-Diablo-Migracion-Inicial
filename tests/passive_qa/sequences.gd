extends SceneTree

const Atlas := preload("../../scripts/passives/passive_atlas.gd")
const Audit := preload("../../scripts/passive_qa/effect_audit.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not f:
		quit(2)
		return
	var atlas := Atlas.pilot()
	var sequences := 0
	var rejects := 0
	var steps := 0
	var failures := 0
	while f.get_position()<f.get_length() and sequences<2100:
		var row: Dictionary=JSON.parse_string(f.get_line())
		var state: Dictionary=row.initial
		sequences+=1
		if row.steps.size()!=12:
			failures+=1
			break
		for test in row.steps:
			var before := state.duplicate(true)
			var a: Dictionary=test.a
			var original_auth := a.duplicate(true)
			var result: Variant
			if test.op=="deserialize": result=atlas.deserialize(test.args[0],a,state.revision)
			else: result=atlas.callv(test.op,[state]+test.args+[a])
			steps+=1
			if not Audit._same(test.result,result) or state!=before or a!=original_auth:
				failures+=1
				if failures<=3: printerr("Secuencia ",sequences," paso ",steps," ",test.op)
			if not test.ok: rejects+=1
			elif result is Dictionary: state=result
	if sequences!=2100 or steps!=25200 or f.get_position()!=f.get_length() or rejects==0: failures+=1
	print("secuencias=",sequences," operaciones=",steps," rechazos=",rejects," fallos=",failures)
	quit(1 if failures else 0)
