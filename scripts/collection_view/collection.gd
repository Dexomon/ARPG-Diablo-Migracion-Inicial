extends CanvasLayer
## Vista de colección sin ledger/recompensas. Datos sólo de proveedor confiable.
const Catalog := preload("res://scripts/collection_core/catalog.gd")
const Preview := preload("model_preview.gd")
const TYPES := ["all","bestiary","discovery","campaign","page","title","achievement"]
const TITLES := ["Todas","Bestiario","Descubrimientos","Campaña","Páginas","Títulos","Logros"]
const BRONZE := Color("#d6ab74")
var panel: PanelContainer
var _provider := Callable()
var _table: ItemList
var _category: OptionButton
var _filter: OptionButton
var _search: LineEdit
var _status: Label
var _title: Label
var _detail: Label
var _art: Label
var _preview: SubViewportContainer
var _progress: ProgressBar
var _close: Button
var _entries: Array[Dictionary]=[]
var _visible_rows: Array[Dictionary]=[]
var _unlocked: Dictionary={}
var _counts: Dictionary={}
var _valid_data:=false
var _busy:=false

func _ready() -> void:
	_ensure()

func configure(provider: Callable) -> void:
	if _busy:
		return
	_provider=provider
	refresh()

func toggle() -> bool:
	_ensure()
	if panel.visible:
		panel.hide()
		_reset_detail()
	else:
		panel.show()
		refresh()
		_close.grab_focus()
	return panel.visible

func _unhandled_key_input(event: InputEvent) -> void:
	if is_instance_valid(panel) and panel.visible and event is InputEventKey and event.keycode==KEY_ESCAPE and event.pressed and not event.echo:
		toggle()
		get_viewport().set_input_as_handled()

func _ensure() -> void:
	if is_instance_valid(panel):
		return
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=21
	_entries=Catalog.list_entries("all")
	panel=PanelContainer.new()
	panel.name="CollectionPanel"
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=32
	panel.offset_right=-32
	panel.offset_top=24
	panel.offset_bottom=-24
	panel.theme=_theme()
	panel.hide()
	var margin:=MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,16)
	panel.add_child(margin)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	margin.add_child(body)
	var head:=HBoxContainer.new()
	body.add_child(head)
	var heading:=_label("Códice y bestiario",24)
	heading.add_theme_color_override("font_color",BRONZE)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	_close=Button.new()
	_close.name="Close"
	_close.text="Cerrar · Esc"
	head.add_child(_close)
	_close.pressed.connect(func():toggle())
	var controls:=HBoxContainer.new()
	body.add_child(controls)
	_category=OptionButton.new()
	_category.name="Categories"
	for title in TITLES:
		_category.add_item(title)
	controls.add_child(_category)
	_category.item_selected.connect(func(_i:int):_render())
	_filter=OptionButton.new()
	_filter.name="Filter"
	for name_ in ["Todos","Descubiertos","Sin descubrir"]:
		_filter.add_item(name_)
	controls.add_child(_filter)
	_filter.item_selected.connect(func(_i:int):_render())
	_search=LineEdit.new()
	_search.name="Search"
	_search.placeholder_text="Buscar descubiertos..."
	_search.max_length=80
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	controls.add_child(_search)
	_search.text_changed.connect(func(_s:String):_render())
	_status=_label("",16)
	_status.name="ProgressText"
	body.add_child(_status)
	_progress=ProgressBar.new()
	_progress.name="Progress"
	_progress.show_percentage=false
	_progress.custom_minimum_size.y=12
	body.add_child(_progress)
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	_table=ItemList.new()
	_table.name="Entries"
	_table.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_table.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_table.size_flags_stretch_ratio=1.2
	_table.item_selected.connect(_select)
	columns.add_child(_table)
	var frame:=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.custom_minimum_size.x=280
	columns.add_child(frame)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	frame.add_child(scroll)
	var detail_box:=VBoxContainer.new()
	detail_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(detail_box)
	_title=_label("",21)
	_title.name="DetailTitle"
	_title.add_theme_color_override("font_color",BRONZE)
	detail_box.add_child(_title)
	_detail=_label("",16)
	_detail.name="DetailText"
	detail_box.add_child(_detail)
	_preview=Preview.new()
	_preview.name="ModelPreview"
	detail_box.add_child(_preview)
	_art=_label("",14)
	_art.name="ArtworkStatus"
	detail_box.add_child(_art)
	_reset_detail()

func refresh() -> void:
	_ensure()
	if _busy:
		return
	_unlocked={}
	_counts={}
	_valid_data=false
	if _provider.is_valid():
		_busy=true
		var raw: Variant=_provider.call()
		_busy=false
		if _validate(raw):
			_valid_data=true
			_counts=raw.counts.duplicate(true)
			for id in raw.unlocked:
				_unlocked[id]=true
	_render()

func _render() -> void:
	_table.clear()
	_visible_rows.clear()
	_reset_detail()
	var kind: String=TYPES[_category.selected]
	var query:=_search.text.strip_edges().to_lower()
	var total:=0
	var opened:=0
	var number:=0
	for row in _entries:
		if kind!="all" and row.kind!=kind:
			continue
		total+=1
		var known:=_unlocked.has(row.id)
		if known:
			opened+=1
		if (_filter.selected==1 and not known) or (_filter.selected==2 and known):
			continue
		# Never use secret names, IDs, text or models to match an unknown entry.
		if not query.is_empty() and (not known or not (row.name.to_lower().contains(query) or row.description.to_lower().contains(query))):
			continue
		number+=1
		_table.add_item(row.name if known else "Entrada sin descubrir")
		if not known:
			_table.set_item_custom_fg_color(_table.item_count-1,Color("#a9a09c"))
		_visible_rows.append(row if known else {})
	_status.text="%d / %d descubiertos · %d visibles"%[opened,total,number] if _valid_data else "Datos no disponibles · %d entradas ocultas"%total
	_progress.max_value=maxi(1,total)
	_progress.value=opened
	for i in range(TYPES.size()):
		var n:=0
		var k:=0
		for row in _entries:
			if TYPES[i]=="all" or row.kind==TYPES[i]:
				n+=1
				k+=int(_unlocked.has(row.id))
		_category.set_item_text(i,"%s (%d/%d)"%[TITLES[i],k,n])

func _select(index: int) -> void:
	_reset_detail()
	if index<0 or index>=_visible_rows.size():
		return
	var row: Dictionary=_visible_rows[index]
	if row.is_empty():
		_title.text="Entrada sin descubrir"
		_detail.text="Explorá y registrá nuevos hallazgos para consultar esta ficha."
		_art.text="Ilustración oculta"
		return
	_title.text=row.name
	_detail.text=row.description
	if row.unlockKind!="initial":
		_detail.text+="\nRegistro: %d"%int(_counts.get(row.unlockKind+"/"+row.targetId,0))
	if row.kind=="bestiary" and _preview.show_creature(row.targetId):
		_art.text="Modelo original de Edran · vista estática"
	else:
		_art.text="Sin modelo o ilustración disponible"

func _reset_detail() -> void:
	_preview.clear()
	_title.text="Elegí una ficha"
	_detail.text="Consultá tus descubrimientos."
	_art.text=""

func _validate(raw: Variant) -> bool:
	# Full CollectionState or authorized projection without receipts.
	if typeof(raw)!=TYPE_DICTIONARY or raw.size() not in [5,6]:
		return false
	for key in raw:
		if typeof(key)!=TYPE_STRING or key not in ["version","characterId","revision","counts","unlocked","receipts"]:
			return false
	if typeof(raw.get("version"))!=TYPE_STRING or raw.version!="edran-collection-1" or not _ascii(raw.get("characterId"),80):
		return false
	if typeof(raw.get("revision"))!=TYPE_INT or raw.revision<0 or raw.revision>4096 or typeof(raw.get("counts"))!=TYPE_DICTIONARY or raw.counts.size()>160 or typeof(raw.get("unlocked"))!=TYPE_ARRAY or raw.unlocked.size()>153:
		return false
	if raw.has("receipts") and (typeof(raw.receipts)!=TYPE_ARRAY or raw.receipts.size()!=raw.revision):
		return false
	var by_id: Dictionary={}
	var keys: Dictionary={"defeat/all":true,"defeat/elite":true,"defeat/boss":true,"bestiary/distinct":true,"campaign/all":true,"page/all":true,"activity/rift":true}
	for row in _entries:
		by_id[row.id]=row
		if row.unlockKind!="initial":
			keys[row.unlockKind+"/"+row.targetId]=true
	for key in raw.counts:
		if not _ascii(key,100) or not keys.has(key) or typeof(raw.counts[key])!=TYPE_INT or raw.counts[key]<1 or raw.counts[key]>1000000:
			return false
		if (key.begins_with("discover/") or key.begins_with("page/legacy-page-") or (key.begins_with("campaign/") and key!="campaign/all")) and raw.counts[key]!=1:
			return false
	var seen: Dictionary={}
	for id in raw.unlocked:
		if not _ascii(id,80) or not by_id.has(id) or seen.has(id):
			return false
		var row: Dictionary=by_id[id]
		if row.unlockKind!="initial" and raw.counts.get(row.unlockKind+"/"+row.targetId,0)<row.threshold:
			return false
		seen[id]=true
	return true

static func _ascii(v: Variant,limit: int) -> bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>limit:
		return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-":
			return false
	return true

static func _label(value: String,size_: int) -> Label:
	var l:=Label.new()
	l.text=value
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",size_)
	return l

static func _theme() -> Theme:
	var t:=Theme.new()
	t.default_font_size=16
	t.set_color("font_color","Label",Color("#eee4d6"))
	var flat:=StyleBoxFlat.new()
	flat.bg_color=Color("#222020")
	flat.border_color=Color("#98704e")
	flat.set_border_width_all(1)
	flat.set_corner_radius_all(5)
	flat.content_margin_left=12
	flat.content_margin_right=12
	flat.content_margin_top=8
	flat.content_margin_bottom=8
	t.set_stylebox("panel","PanelContainer",flat)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var b:=StyleBoxFlat.new()
		b.bg_color=Color("#58412f") if state in ["hover","pressed"] else Color("#352c27")
		b.border_color=BRONZE if state=="focus" else Color("#73583c")
		b.set_border_width_all(1)
		b.draw_center=state!="focus"
		b.content_margin_left=10
		b.content_margin_right=10
		b.content_margin_top=6
		b.content_margin_bottom=6
		t.set_stylebox(state,"Button",b)
		t.set_stylebox(state,"OptionButton",b)
	return t
