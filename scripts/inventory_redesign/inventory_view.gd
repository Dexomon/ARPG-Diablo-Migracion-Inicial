extends PanelContainer

signal action_requested(request: Dictionary)
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Symbols = preload("res://scripts/ui/item_symbols.gd")
const Catalog = preload("res://scripts/items/catalog.gd")
const COLORS := {"común":"ceccc5","poco común":"84c2ac","épico":"bda2e5","legendario":"f1ab68","mítico":"ed8f94"}
var art := Symbols.new()
var revision := -1
var rows: Array = []
var equipped := ItemList.new()
var bag := ItemList.new()
var stones := ItemList.new()
var filter := OptionButton.new()
var detail := Label.new()
var pending := {}

# Read adapters take copies from Inventory and WorkshopAuthority. The comparison
# callback is arena._compare_item (or an equivalent calibrated provider).
static func capture(inventory, workshop, compare: Callable, rev: int) -> Dictionary:
	var result := []
	var sockets := {}
	var shop: Dictionary = workshop.snapshot().get("shop",{}) if workshop != null else {}
	for wrapper in shop.get("items",[]): sockets[wrapper.original.id] = wrapper.sockets
	for location in ["equipment","bag"]:
		var items: Array = inventory.equipment().values() if location == "equipment" else inventory.bag()
		for item in items:
			var original: Dictionary = item.duplicate(true)
			if not original.has("slot"): original.slot = Catalog.base(original.base_id).slot
			result.append({"item":original,"location":location,"label":inventory.label_for(item),
				"description":inventory.details_for(item),"identity":workshop.identity(item) if workshop != null else {},
				"sockets":sockets.get(item.id,[]),"comparison":compare.call(item.id) if location=="bag" and compare.is_valid() else {}})
	return {"revision":rev,"items":result,"gems":shop.get("loose",[])}

func _ready() -> void:
	theme = Style.theme()
	var frame := VBoxContainer.new()
	add_child(frame)
	var header := HBoxContainer.new()
	frame.add_child(header)
	Style.label(header,"Arsenal de Edran",Style.ACCENT,26).size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(filter)
	filter.item_selected.connect(func(_i): _draw_items())
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	frame.add_child(columns)
	for pair in [[equipped,"Equipo"],[bag,"Mochila"],[stones,"Gemas"]]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = SIZE_EXPAND_FILL
		columns.add_child(col)
		Style.label(col,pair[1],Style.ACCENT)
		var grid: ItemList = pair[0]
		col.add_child(grid)
		grid.size_flags_vertical = SIZE_EXPAND_FILL
		grid.max_columns = 0
		grid.fixed_column_width = 82
		grid.icon_mode = ItemList.ICON_MODE_TOP
		grid.fixed_icon_size = Vector2i(36,36)
		grid.allow_rmb_select = true
		grid.item_selected.connect(func(i): detail.text = grid.get_item_tooltip(i))
		grid.item_clicked.connect(func(i,_pos,button): if button == MOUSE_BUTTON_RIGHT or (grid == stones and button == MOUSE_BUTTON_LEFT): _request(grid,i))
		grid.item_activated.connect(func(i): _request(grid,i))
	frame.add_child(detail)
	detail.max_lines_visible = 4
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func configure(model: Dictionary) -> bool:
	return refresh(model)

func refresh(model: Dictionary) -> bool:
	if not is_node_ready() or not model.get("revision") is int or model.revision <= revision: return false
	if not model.get("items") is Array or not model.get("gems") is Array: return false
	var seen := {}
	for row in model.items:
		if not row is Dictionary or not row.get("item") is Dictionary or row.get("location") not in ["equipment","bag"]: return false
		if not row.item.get("id") is String or row.item.id.is_empty() or seen.has(row.item.id): return false
		if not row.get("label") is String or not row.get("sockets") is Array: return false
		seen[row.item.id] = true
	for gem in model.gems:
		if not gem is Dictionary or not gem.get("id") is String or not gem.get("type") is String or not gem.has("rank") or gem.id.is_empty() or seen.has(gem.id): return false
		seen[gem.id] = true
	revision = model.revision
	rows = model.items.duplicate(true)
	pending.clear()
	detail.text = "Pasá el mouse para ver atributos. Doble clic o clic derecho para equipar; clic en gema para engarzar."
	filter.clear()
	filter.add_item("Todas las ranuras")
	for row in rows:
		var slot := str(row.item.get("slot",""))
		if not slot.is_empty() and filter.get_item_index(slot.hash()) < 0: filter.add_item(slot,slot.hash())
	_draw_items()
	stones.clear()
	for gem in model.gems:
		var title := "%s · %s" % [gem.type,gem.rank]
		var i := stones.add_item(title,art.gem_icon(gem))
		stones.set_item_metadata(i,gem.id)
		stones.set_item_tooltip(i,title)
	return true

func _draw_items() -> void:
	equipped.clear()
	bag.clear()
	for row in rows:
		var grid := equipped if row.location == "equipment" else bag
		if grid == bag and filter.selected > 0 and row.item.slot != filter.get_item_text(filter.selected): continue
		var identity: Dictionary = row.get("identity",{})
		var name_text := art.item_title(row.item,identity,row.label)
		var i := grid.add_item(name_text,art.item_icon(row.item,identity))
		grid.set_item_metadata(i,row.item.id)
		var rarity := str(row.item.get("displayRarity",row.item.get("rarity","")))
		grid.set_item_custom_fg_color(i,Color(COLORS.get(rarity.to_lower(),"d6d9df")))
		var lines := PackedStringArray([name_text+" · "+rarity,str(row.get("description",""))])
		for gem in row.sockets: lines.append("◇ "+(str(gem.type) if gem is Dictionary else "Libre"))
		var comparison: Dictionary = row.get("comparison",{})
		if comparison.get("available",false):
			for metric in comparison.metrics: lines.append("%s  %s → %s" % [metric.name,metric.old,metric.new])
		elif grid == bag: lines.append(comparison.get("reason","Comparación no disponible"))
		grid.set_item_tooltip(i,"\n".join(lines))

func _request(grid: ItemList, index: int) -> void:
	var id: String = grid.get_item_metadata(index)
	if pending.has(id): return
	pending[id] = true
	var action := "equip" if grid == bag else ("unequip" if grid == equipped else "inspect_gem")
	action_requested.emit({"action":action,"instanceId":id,"revision":revision})
