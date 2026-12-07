extends SceneTree
const E:=preload("res://scripts/map_expansion_content/expanded_map.gd")
func _initialize()->void:
	var counts:=0
	var fail:=0
	var stats:Dictionary={}
	for z in ["f0","c0"]:
		var min_ratio:=10000
		var max_ratio:=0
		var max_dist:=0
		var seeds:Array=[0,1,2,3,4,5,6,7,8,9,42,713,999,4294967295]
		var rng:=RandomNumberGenerator.new()
		rng.seed=12382
		for i in range(100): seeds.append(rng.randi())
		for seed in seeds:
			for difficulty in [0,1,2,3]:
				counts+=1
				var m:=E.generate(z,seed,14 if difficulty%2==0 else 1,difficulty)
				if m.is_empty():
					print("EMPTY ",z," ",seed," ",difficulty)
					fail+=1
					continue
				# Sampling generation and distance; exhaustive metrics/validator in 042B.
				var dist:=E._distance_max(m)
				var baseline:=E._count(E.Gen.generate(z,seed,1,difficulty).tiles)
				var ratio:=floori(1000.0*E._count(m.tiles)/baseline)
				min_ratio=mini(min_ratio,ratio)
				max_ratio=maxi(max_ratio,ratio)
				max_dist=maxi(max_dist,dist)
				if ratio<1700 or ratio>2400 or dist>24:
					print("MISS ",z," ",seed," ",difficulty," ",ratio," ",dist)
					fail+=1
		stats[z]=[min_ratio,max_ratio,max_dist]
		print(z," done ",stats[z]," cases=",counts," failures=",fail)
	print("STRESS ",counts," cases; ",fail," failures; ",stats)
	quit(0 if fail==0 else 1)
