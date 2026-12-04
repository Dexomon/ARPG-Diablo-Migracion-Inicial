extends SceneTree

const Atlas := preload("../../scripts/passives/passive_atlas.gd")
const Audit := preload("../../scripts/passive_qa/effect_audit.gd")
const SAMPLES := 21

func _summary(values: Array) -> Array:
	values.sort()
	return [values[values.size()>>1],values[ceili(.95*values.size())-1]]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not f:
		quit(2)
		return
	var failures := 0
	var rows := 0
	while f.get_position()<f.get_length() and rows<4:
		var row: Dictionary=JSON.parse_string(f.get_line())
		var def: Dictionary=row.def
		var samples := {"create_us":[],"quote_us":[],"allocate_us":[],"refund_us":[],"retained_bytes":[]}
		var atlas: RefCounted
		for i in range(-1,SAMPLES):
			atlas=null
			var memory := OS.get_static_memory_usage()
			var t := Time.get_ticks_usec()
			atlas=Atlas.create(def)
			var elapsed := Time.get_ticks_usec()-t
			var held := OS.get_static_memory_usage()-memory
			if atlas==null:
				quit(1)
				return
			if i>=0:
				samples.create_us.append(elapsed)
				samples.retained_bytes.append(held)
			var q: Dictionary=row.queries[maxi(0,i)%7]
			var s: Dictionary=atlas.empty(q.a.cls,q.a)
			t=Time.get_ticks_usec()
			var route: Dictionary=atlas.quote(s,q.target,q.a)
			elapsed=Time.get_ticks_usec()-t
			if i>=0: samples.quote_us.append(elapsed)
			if not Audit._same(q.expected,route): failures+=1
			t=Time.get_ticks_usec()
			var bought: Dictionary=atlas.allocate(s,q.near,q.a)
			elapsed=Time.get_ticks_usec()-t
			if i>=0: samples.allocate_us.append(elapsed)
			if bought.get("allocated")!=[q.near]: failures+=1
			t=Time.get_ticks_usec()
			var refunded: Dictionary=atlas.refund(bought,q.near,q.a)
			elapsed=Time.get_ticks_usec()-t
			if i>=0: samples.refund_us.append(elapsed)
			if refunded.get("allocated")!=[] or refunded.get("revision")!=2: failures+=1
		for key in samples: samples[key]=_summary(samples[key])
		print(def.nodes.size()," nodos ",def.edges.size()," aristas ",JSON.stringify(samples))
		rows+=1
	if rows!=4 or f.get_position()!=f.get_length(): failures+=1
	print("fallos=",failures)
	quit(1 if failures else 0)
