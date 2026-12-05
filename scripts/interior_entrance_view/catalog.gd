extends RefCounted
## Original visual variants, selected from the canonical directed gate and local biome.
const World:=preload("res://scripts/world_core/world_catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
const BIOMES:=["forest","ash","frost","citadel","abyss"]
# id, destination kind, biome override (empty = fallback), motif, material accent
const ROWS:=[
	["stone-mouth","cave","","boulder","#7c8e85"],
	["shaft-timbers","mine","","beam","#b38c59"],
	["timber-threshold","house","","roof","#bd9468"],
	["cellar-posts","basement","","steps","#807c74"],
	["broken-pillars","ruins","","column","#a49da6"],
	["fang-markers","lair","","fang","#bb7770"],
	["trail-stones","field","","trail","#8fa982"],
	["refuge-lanterns","hub","","lantern","#e4bd77"],
	["service-doorposts","interior","","door","#bd9164"],
	["root-mouth","cave","forest","root","#a89b63"],
	["cinder-shaft","mine","ash","rail","#ce9858"],
	["ice-mouth","cave","frost","ice","#a8e1f3"],
	["winter-timber","house","frost","snowroof","#bbdce8"],
	["bronze-remnants","ruins","citadel","broken","#ae8fbb"],
	["obsidian-fangs","lair","abyss","obsidian","#db6957"]
]
static func _record(row:Array)->Dictionary:
	return {"id":row[0],"kind":row[1],"biome":row[2],"motif":row[3],"accent":row[4]}
static func list_variants()->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for row in ROWS:
		result.append(_record(row))
	return result
static func biome_for_gate(gate:Dictionary)->String:
	if not _valid_gate(gate):
		return ""
	var source:=Regions.get_region(gate.from)
	if not source.is_empty():
		return source.biome
	var target:=Regions.get_region(gate.to)
	return target.biome if not target.is_empty() else "forest"
static func get_variant(gate:Dictionary,biome:String)->Dictionary:
	if biome not in BIOMES or biome_for_gate(gate)!=biome:
		return {}
	var kind:String=World.get_zone(gate.to).kind
	var fallback:Dictionary={}
	for row in ROWS:
		if row[1]!=kind:
			continue
		if row[2]==biome:
			return _record(row)
		if row[2]=="":
			fallback=_record(row)
	return fallback
static func _valid_gate(gate:Dictionary)->bool:
	if gate.size()!=4:
		return false
	for key in ["id","from","to","returnGateId"]:
		if typeof(gate.get(key))!=TYPE_STRING or gate[key].length()>64:
			return false
	var canonical:=World.get_gate(gate.from,gate.to)
	return not canonical.is_empty() and canonical==gate
