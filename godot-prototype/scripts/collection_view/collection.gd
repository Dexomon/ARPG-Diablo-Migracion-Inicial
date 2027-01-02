extends CanvasLayer
## Vista de colección sin ledger/recompensas. Datos sólo de proveedor confiable.
const Catalog := preload("res://scripts/collection_core/catalog.gd")
const PoseView = preload("res://scripts/integration_c/c136_pose_view.gd")
var _pose := PoseView.new()
const Preview := preload("model_preview.gd")
const TYPES := ["all","bestiary","discovery","campaign","page","title","achievement"]
const TITLES := ["Todas","Bestiario","Descubrimientos","Campaña","Páginas","Títulos","Logros"]
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
const BRONZE := Obsidian.GOLD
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
var _preview: Preview
var _progress: ProgressBar
var _close: Button
var _entries: Array[Dictionary]=[]
var _visible_rows: Array[Dictionary]=[]
var _unlocked: Dictionary={}
var _counts: Dictionary={}
var _valid_data:=false
var _busy:=false
const FieldIndex = preload("res://scripts/integration_c/c136_field_index.gd")
var _field := FieldIndex.new()
var _refine := HBoxContainer.new()
var _act := OptionButton.new()
var _attack := OptionButton.new()
var _related := OptionButton.new()
var _links := HBoxContainer.new()
var _link_help := Label.new()
var _back := Button.new()
var _scroll: ScrollContainer
var _selected_id := ""
var _trail: Array[String] = []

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
	Obsidian.mount(panel,0)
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
	Obsidian.heading(heading)
	Obsidian.illustrate(heading,"codex")
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	_close=Button.new()
	_close.name="Close"
	_close.text="Cerrar · Esc"
	head.add_child(_close)
	Obsidian.close(_close)
	_close.pressed.connect(func():toggle())
	var controls:=HBoxContainer.new()
	body.add_child(controls)
	_category=OptionButton.new()
	_category.name="Categories"
	_category.tooltip_text = "Elegí una sección del Códice"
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
	_search.clear_button_enabled=true
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	controls.add_child(_search)
	_search.text_changed.connect(func(_s:String):_render())
	_refine.name = "FieldFilters"
	body.add_child(_refine)
	_act.add_item("Todos los actos")
	for i in FieldIndex.World.ACTS.size():
		_act.add_item("Acto %d · %s"%[i+1,FieldIndex.World.ACTS[i]])
	for kind in FieldIndex.FILTERS:
		_attack.add_item(FieldIndex.SHAPES.get(kind,"Guardianes" if kind=="guardian" else "Todos los ataques"))
	_act.tooltip_text = "Filtrar fichas descubiertas por acto"
	_attack.tooltip_text = "Filtrar criaturas conocidas por ataque o guardián"
	for picker: OptionButton in [_act,_attack]:
		_picker(_refine,picker)
		picker.item_selected.connect(func(_i: int): _render())
	var reset := Button.new()
	reset.text = "Restablecer"
	reset.tooltip_text = "Mostrar todas las entradas de esta categoría"
	Obsidian.tab(reset)
	_refine.add_child(reset)
	reset.pressed.connect(func():
		_act.select(0)
		_attack.select(0)
		_filter.select(0)
		_search.clear()
		_render())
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
	_table.add_theme_constant_override("v_separation",20)
	_table.add_theme_font_size_override("font_size",17)
	_table.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_table.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_table.size_flags_stretch_ratio=1.2
	_table.item_selected.connect(_select)
	columns.add_child(_table)
	var frame:=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.custom_minimum_size.x=280
	frame.add_theme_stylebox_override("panel",Obsidian.box(Obsidian.GLASS,Obsidian.LINE,18))
	columns.add_child(frame)
	var scroll:=ScrollContainer.new()
	_scroll = scroll
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	frame.add_child(scroll)
	var detail_box:=VBoxContainer.new()
	detail_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(detail_box)
	_title=_label("",21)
	_title.name="DetailTitle"
	_title.add_theme_color_override("font_color",BRONZE)
	_title.add_theme_font_override("font",Obsidian.BOLD)
	detail_box.add_child(_title)
	_detail=_label("",16)
	_detail.name="DetailText"
	detail_box.add_child(_detail)
	_back.text = "Volver a la ficha anterior"
	Obsidian.tab(_back)
	_back.pressed.connect(_go_back)
	detail_box.add_child(_back)
	detail_box.move_child(_back,0)
	_link_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_link_help.add_theme_color_override("font_color",Obsidian.JADE)
	detail_box.add_child(_link_help)
	detail_box.add_child(_links)
	_picker(_links,_related)
	_related.tooltip_text = "Consultar otra ficha sin viajar ni cambiar la misión"
	var open_link := Button.new()
	open_link.text = "Ver ficha"
	Obsidian.tab(open_link)
	_links.add_child(open_link)
	open_link.pressed.connect(_go_to_link)
	_preview=Preview.new()
	_preview.name="ModelPreview"
	detail_box.add_child(_pose)
	_art=_label("",14)
	_art.name="ArtworkStatus"
	_pose.setup(_preview,_art)
	_pose.field_opened.connect(_reveal_field)
	detail_box.add_child(_art)
	_reset_detail()

func _reveal_field() -> void:
	var selected := _selected_id
	await get_tree().process_frame
	if panel.visible and selected==_selected_id and _preview.visible:
		_scroll.scroll_vertical = int(_pose.position.y)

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
	_field.rebuild(_entries,_unlocked)
	_render()

func _render() -> void:
	_table.clear()
	_visible_rows.clear()
	_reset_detail()
	var kind: String=TYPES[_category.selected]
	_refine.visible = kind in ["bestiary","discovery"]
	_attack.visible = kind=="bestiary"
	var act := _act.selected-1 if _refine.visible else -1
	var attack: String = FieldIndex.FILTERS[_attack.selected] if _attack.visible else ""
	var query := FieldIndex.fold(_search.text)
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
		if not _field.matches(row.id,query,act,attack):
			continue
		number+=1
		var card := _field.get_card(row.id)
		var caption: String = card.get("name","Entrada sin descubrir")
		_table.add_item(caption)
		if known and int(card.get("act",-1))>=0:
			_table.set_item_tooltip(_table.item_count-1,"%s · Acto %d"%[caption,card.act+1])
		if not known:
			_table.set_item_custom_fg_color(_table.item_count-1,Obsidian.SOFT)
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
	_show_card(row)

static func _picker(box: HBoxContainer, picker: OptionButton) -> void:
	picker.fit_to_longest_item = false
	picker.clip_text = true
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.custom_minimum_size.y = 36
	box.add_child(picker)

func _go_to_link() -> void:
	if _related.selected<0 or _selected_id.is_empty(): return
	var target := str(_related.get_item_metadata(_related.selected))
	if not _unlocked.has(target): return
	_trail.append(_selected_id)
	if _trail.size()>32: _trail.pop_front()
	_show_card(Catalog.get_entry(target))
	_back.grab_focus()

func _go_back() -> void:
	if _trail.is_empty(): return
	var id: String = _trail.pop_back()
	_show_card(Catalog.get_entry(id))
	if _back.visible: _back.grab_focus()
	else: _table.grab_focus()

func _show_card(row: Dictionary) -> void:
	if row.is_empty() or not _unlocked.has(row.id): return
	var card := _field.get_card(row.id)
	if card.is_empty(): return
	_selected_id = row.id
	_scroll.scroll_vertical = 0
	_pose.reset()
	_title.text = card.name
	_detail.text = card.text
	_back.visible = not _trail.is_empty()
	_related.clear()
	for id: String in card.links:
		_related.add_item(_field.link_name(id))
		_related.set_item_metadata(_related.item_count-1,id)
	_links.visible = _related.item_count>0
	_link_help.visible = _links.visible
	_link_help.text = "Hábitats posibles en zonas visitadas" if row.kind=="bestiary" else "Conexiones visitadas y posibles enemigos conocidos"
	if row.unlockKind!="initial":
		_detail.text+="\nRegistro: %d"%int(_counts.get(row.unlockKind+"/"+row.targetId,0))
	if row.kind=="bestiary":
		_pose.select_creature(row.targetId)
	else:
		_art.text="Sin modelo o ilustración disponible"

func _reset_detail() -> void:
	_selected_id = ""
	_trail.clear()
	_back.hide()
	_links.hide()
	_link_help.hide()
	_related.clear()
	_scroll.scroll_vertical = 0
	_pose.reset()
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
