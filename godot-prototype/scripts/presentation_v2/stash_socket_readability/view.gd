extends VBoxContainer
const Projection=preload("res://scripts/presentation_v2/stash_socket_readability/projection.gd")
var _list:ItemList
var _detail:Label
var _filter:OptionButton
var _data:Dictionary={}
var _revision:=-1
func _ready()->void:
	_filter=OptionButton.new()
	for label in ["Todas las ubicaciones","Mochila","Alijo","Equipado"]:_filter.add_item(label)
	add_child(_filter)
	_filter.item_selected.connect(func(_i):_refresh_list())
	_list=ItemList.new()
	_list.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_list.custom_minimum_size.y=90
	_list.max_columns=1
	_list.allow_reselect=true
	add_child(_list)
	_list.item_selected.connect(_select)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_detail=Label.new()
	_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(_detail)
	_refresh_list()
func consume(snapshot:Dictionary)->bool:
	if not is_node_ready():return false
	var next:=Projection.snapshot(snapshot)
	if next.is_empty() or next.revision<=_revision:return false
	_data=next
	_revision=next.revision
	_refresh_list()
	return true
func _refresh_list()->void:
	_list.clear()
	_detail.text="Seleccioná una pieza para ver sus engarces."
	var location:String=["","bag","stash","equipped"][_filter.selected]
	for row in _data.get("rows",[]):
		if not location.is_empty() and row.locationId!=location:continue
		var i:=_list.add_item(row.title+" · "+row.location)
		_list.set_item_metadata(i,row)
		_list.set_item_tooltip(i,row.title+"\n"+row.location+"\n"+row.socketText)
	if _list.item_count==0:_detail.text="No hay piezas en esta ubicación."
func _select(index:int)->void:
	var row:Dictionary=_list.get_item_metadata(index)
	_detail.text=row.title+"\n"+row.location+" · "+row.slot+"\n"+row.socketText
func clear()->void:
	_data.clear()
	_revision=-1
	if is_node_ready():_refresh_list()
