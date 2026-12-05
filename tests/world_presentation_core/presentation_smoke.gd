extends SceneTree
const Style = preload("res://scripts/world_presentation_core/biome_style.gd")
const Props = preload("res://scripts/world_presentation_core/prop_catalog.gd")
const Poi = preload("res://scripts/world_presentation_core/poi_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Region = preload("res://scripts/region_core/region_catalog.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)
func _initialize() -> void:
	var all_props := {}
	var all_poi := {}
	for biome in Region.PALETTES:
		var style := Style.get_style(biome)
		check(style.size() == 7 and style.id == biome and style.musicKey == "ambient-" + biome, "style")
		for key in ["groundColor","wallColor","ambientColor","fogColor"]:
			check(style[key].length() == 7 and style[key].begins_with("#") and Color.html_is_valid(style[key]), "color")
		check(style.propKeys.size() == 3, "base props")
		for id in style.propKeys:
			var p := Props.get_prop(id)
			check(p.size() == 7 and p.biomes == [biome] and not p.blocking, "prop")
			check(not all_props.has(id) and p.visualKey == "decor-" + id, "identity")
			all_props[id] = true
		style.propKeys.clear()
		check(Style.get_style(biome).propKeys.size() == 3,"copy")
	for region in Region.list_regions():
		for id in Region._prop_kinds(region):
			var p := Props.get_prop(id)
			check(not p.is_empty() and p.biomes.has(region.biome) and not p.blocking,"layout reference")
			check(p.dimensions.size() == 3,"dimensions")
			for d in p.dimensions: check(typeof(d) == TYPE_FLOAT and is_finite(d) and d > 0 and d <= 2,"bounded")
			all_props[id] = true
			p.dimensions[0] = -1
			check(Props.get_prop(id).dimensions[0] > 0,"copy")
	check(all_props.size() == 18,"full coverage")
	for zone in World.list_zones():
		var rows := Poi.list_for_zone(zone.id)
		var gates := 0
		check(not rows.is_empty(),"zone")
		for p in rows:
			check(p.size() == 6 and p.zoneId == zone.id and not all_poi.has(p.id),"poi identity")
			all_poi[p.id] = true
			check(not p.name.is_empty() and not p.description.is_empty() and not p.source.is_empty(),"poi metadata")
			if p.kind == "gate":
				gates += 1
				var to: String = p.id.get_slice("/",3)
				check(World.list_neighbors(zone.id).has(to) and p.source == "WORLD_API:" + World.get_gate(zone.id,to).id,"gate association")
		check(gates == World.list_neighbors(zone.id).size(),"all gates")
		rows[0].name = "wrong"
		check(Poi.list_for_zone(zone.id)[0].name != "wrong","copy")
	check(Style.get_style("town").is_empty() and Props.get_prop("../root").is_empty() and Poi.list_for_zone("w0").is_empty(),"invalid")
	print("WORLD_PRESENTATION: ", checks," checks; ",failures," failures; ",all_poi.size()," POI")
	quit(1 if failures else 0)
