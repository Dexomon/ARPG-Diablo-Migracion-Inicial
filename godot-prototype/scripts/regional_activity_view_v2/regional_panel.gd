extends VBoxContainer
const Model = preload("view_model.gd")
const LegacyBoard = preload("res://scripts/activity_board_view/board.gd")
const LegacyResults = preload("res://scripts/activity_board_view/results.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
var _last: Dictionary={}
var _rows: VBoxContainer
var _heading: Label

func _ready()->void:
	theme=Style.theme()
	_heading=Label.new()
	_heading.text="Actividades regionales"
	_heading.add_theme_font_size_override("font_size",24)
	add_child(_heading)
	var legend:=Label.new()
	var labels: PackedStringArray=[]
	for row in Model.legend():
		labels.append(row.label)
	legend.text=" · ".join(labels)
	legend.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(legend)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_rows=VBoxContainer.new()
	_rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(_rows)

func refresh(snapshot: Dictionary)->bool:
	if not is_node_ready():
		return false
	var projected := Model.project(snapshot)
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	if projected.is_empty() or (not _last.is_empty() and (_last.characterId!=projected.characterId or _last.revision>projected.revision)):
		_heading.text="Actividades regionales — datos no disponibles"
		return false
	_last=projected
	_heading.text="Actividades regionales — EJEMPLO, no jugable" if projected.fixture else "Actividades regionales — consulta"
	for row in projected.rows:
		var card:=PanelContainer.new()
		card.add_theme_stylebox_override("panel",Style.box(Style.CARD,Style.BORDER,12))
		_rows.add_child(card)
		var col:=VBoxContainer.new()
		card.add_child(col)
		for line in [row.title+" · "+row.familyLabel,row.zone+" · "+row.statusLabel,row.objective]:
			var label:=Label.new()
			label.text=line
			label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			col.add_child(label)
		var bar:=ProgressBar.new()
		bar.max_value=row.goal
		bar.value=row.progress
		bar.show_percentage=false
		col.add_child(bar)
		var count:=Label.new()
		count.text="%d / %d"%[row.progress,row.goal]
		col.add_child(count)
	if projected.rows.is_empty():
		var empty:=Label.new()
		empty.text="Sin actividades confirmadas."
		_rows.add_child(empty)
	return true

## Legacy expedition board styling/validation remains owned by existing panel.
## Disable all operations on its copy; no request is connected to authority.
static func read_only_legacy(model: Dictionary)->Dictionary:
	var copy:=model.duplicate(true)
	copy["capabilities"]={"start":false,"quote":false,"claim":false,"abandon":false}
	return copy

## Optional standalone legacy views. Caller must add to tree before refresh.
## No action_requested signal is connected to gameplay; all economic actions disabled.
static func make_legacy_view(result: bool=false) -> Control:
	if result:
		return LegacyResults.new()
	return LegacyBoard.new()
