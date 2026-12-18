extends SceneTree
const R = preload("res://scripts/world_v2/world_regression_pack/regression.gd")
func _initialize() -> void:
	var first := 0
	var stop := 100
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[0].is_valid_int() and args[1].is_valid_int():
		first=int(args[0])
		stop=int(args[1])
	if first<0 or first>=stop or stop>100:
		quit(1)
		return
	var cases := 0
	var returns := 0
	for seed in range(first,stop):
		var rows := []
		for zone in R.World.list_regions():
			var m := R.Fixture.layout(zone.id,seed,zone.actIndex*14+1+seed%14,seed%4)
			var result := R.check(m)
			if result.is_empty():
				printerr("regression ",zone.id," seed ",seed)
				quit(1)
				return
			if zone.kind=="field":
				var hub := R.Fixture.Hubs.generate_hub("hub/act-"+str(zone.actIndex),seed)
				if not R.roundtrip(m,hub):
					printerr("roundtrip ",zone.id," seed ",seed)
					quit(1)
					return
				returns+=1
			rows.append(result)
			cases+=1
		print("REGRESSION ",JSON.stringify(rows))
	print("103B layouts=",cases," returns=",returns," range=",first,"..",stop-1)
	quit(0 if cases==35*(stop-first) and returns==5*(stop-first) else 1)
