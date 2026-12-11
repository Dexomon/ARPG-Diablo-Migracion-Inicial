extends SceneTree
const Layout = preload("res://scripts/world_v2/layout/acts_ii_v/act_iii_layout.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Boundary = preload("res://scripts/world_v2/layout/hub_links/boundary.gd")

func _initialize() -> void:
	var checks := 0
	for id in ["f2","c2","h2","r2","m2","s2","l2"]:
		for seed in range(100):
			var m := Layout.generate_act_iii(id,seed,29+seed%14,seed%4)
			if m.is_empty() or not Layout.validate_act_iii(m):
				push_error("Generation failed: %s %d" % [id,seed])
				quit(1)
				return
			var seen := {}
			for pack in m.packs:
				if pack.members.size()<6 or pack.members.size()>15:
					quit(1)
					return
				for member in pack.members:
					var p := Vector2i(member.x,member.y)
					if seen.has(p) or m.tiles[p.y][p.x]!=0:
						quit(1)
						return
					seen[p]=true
					var eligible := false
					for spec in Ecology.roster(id,member.archetype):
						if spec.creatureId==member.creatureId:
							eligible=true
					if not eligible:
						quit(1)
						return
			if seen.size()!=m.metrics.memberCount or seen.is_empty() or m.gates.size()!=World.neighbors(id).size():
				quit(1)
				return
			for gate in m.gates:
				if World.gate(gate.toZone,id).id!=gate.returnGateId:
					quit(1)
					return
			checks+=1
	for id in ["hub/act-2"]:
		for seed in range(100):
			var h := Hubs.generate_hub(id,seed)
			if h.is_empty() or h!=Hubs.generate_hub(id,seed) or not h.packs.is_empty() or h.gates.size()!=2:
				quit(1)
				return
			for gate in h.gates:
				if h.tiles[gate.y][gate.x]!=0 or World.gate(gate.toZone,id).id!=gate.returnGateId:
					quit(1)
					return
	if Boundary.boundary("f1","f2",0).get("travelAllowed",true):
		quit(1)
		return
	print("ACT III candidate cases: ",checks)
	quit(0)
