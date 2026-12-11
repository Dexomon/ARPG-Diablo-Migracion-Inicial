extends SceneTree
const T = preload("res://scripts/world_v2/regional_treasure_sites/treasure_sites.gd")
const F = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const W = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var errors:=0
	var projected:=0
	if T.references().size()!=35:
		errors+=1
	for region in W.list_regions():
		for seed in range(30):
			var m:=F.layout(region.id,seed,region.actIndex*14+1+seed%14,seed%4)
			if m.is_empty():
				errors+=1
				continue
			var access: Array=[]
			for site in m.sites:
				access.append(site.siteId)
			var p:=T.project(m,access,[],[],[])
			if p.is_empty() or p!=T.project(m,access,[],[],[]):
				errors+=1
				continue
			var seen: Dictionary={}
			for row in p.placements:
				var cell:=Vector2i(row.x,row.y)
				if row.kind=="power" or seen.has(cell):
					errors+=1
				seen[cell]=true
				projected+=1
	print("069B projected=",projected," errors=",errors)
	quit(0 if errors==0 and projected>0 else 1)
