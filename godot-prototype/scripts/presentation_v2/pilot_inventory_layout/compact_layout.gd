extends RefCounted
## Opt-in helper for the existing inventory_panel/backpack grid; no second panel.
const Filters = preload("res://scripts/stash_core/filter_rules.gd")

static func columns_for(width: float, tile: float, gap: float, reserve: float, maximum: int = 6) -> int:
	if not is_finite(width) or not is_finite(tile) or not is_finite(gap) or not is_finite(reserve) or tile <= 0 or gap < 0 or reserve < 0 or maximum < 1:
		return 1
	return clampi(floori((maxf(0.0, width-reserve)+gap)/(tile+gap)),1,maximum)

## Call after existing panel._fit and after tile sizes settle. Grid children,
## metadata, selection and keyboard focus survive; only columns are updated.
static func fit_bag(grid: GridContainer, scroll: ScrollContainer, maximum: int = 6, width_budget: float = -1.0) -> Dictionary:
	if not is_instance_valid(grid) or not is_instance_valid(scroll) or not scroll.is_ancestor_of(grid) or scroll.size.x <= 0:
		return {"available":false}
	var tile := 52.0
	for child in grid.get_children():
		if child is Control and child.visible:
			tile = maxf(tile, child.get_combined_minimum_size().x)
	var gap := float(maxi(0, grid.get_theme_constant("h_separation")))
	# Reserve vertical scrollbar even before it appears (avoids reflow loop).
	var reserve := scroll.get_v_scroll_bar().get_combined_minimum_size().x
	var width := width_budget if is_finite(width_budget) and width_budget > 0.0 else scroll.size.x
	var columns := columns_for(width,tile,gap,reserve,maximum)
	var required := columns*tile+(columns-1)*gap+reserve
	if grid.columns != columns:
		grid.columns = columns
	return {"available":true,"columns":columns,"requiredWidth":required,"fits":required<=width+0.01}

## Optional read model for QA or the existing filter host. Authority owns all
## items, eligibility and metrics. Type is existing baseId, never inferred.
static func view(inventory: Object, rules: Dictionary, base_id: String = "", selected_id: String = "", compare: Callable = Callable()) -> Dictionary:
	if not is_instance_valid(inventory) or not inventory.has_method("bag") or not inventory.has_method("equipment") or not inventory.has_method("mode"):
		return {"available":false}
	var bag: Variant = inventory.call("bag")
	var equipped: Variant = inventory.call("equipment")
	if not bag is Array or not equipped is Dictionary:
		return {"available":false}
	var canonical: bool = inventory.call("mode") == "loot2"
	if canonical and not Filters.validate(rules):
		return {"available":false,"reason":"Filtro inválido"}
	var visible: Array[Dictionary] = []
	var selected := {}
	for item in bag:
		if not item is Dictionary or not item.get("id") is String or item.id.is_empty():
			continue
		if canonical and not Filters.matches(item,rules):
			continue
		if not base_id.is_empty() and item.get("baseId" if canonical else "base_id") != base_id:
			continue
		visible.append(item.duplicate(true))
		if item.id == selected_id:
			selected = item.duplicate(true)
	var comparison := {}
	if not selected.is_empty() and compare.is_valid():
		var quote: Variant = compare.call(selected.id)
		if quote is Dictionary and quote.get("available") == true and quote.get("metrics") is Array:
			var metrics: Array[Dictionary] = []
			for metric in quote.metrics:
				if metric is Dictionary and metric.get("name") in ["DPS básico","Vida máxima","Resistencia","Armadura"] and _finite(metric.get("old")) and _finite(metric.get("new")):
					metrics.append(metric.duplicate(true))
			if not metrics.is_empty():
				comparison = {"available":true,"metrics":metrics}
		elif quote is Dictionary and quote.get("reason") is String:
			comparison = {"available":false,"reason":quote.reason}
	return {"available":true,"total":bag.size(),"visible":visible,"equipment":equipped.duplicate(true),"capacity":inventory.get("capacity"),"selection":selected,"comparison":comparison}

static func _finite(v:Variant)->bool:
	return (v is int or v is float) and is_finite(v)
