extends CanvasLayer
const FieldGuide = preload("res://scripts/integration_c/campaign_guide_panel.gd")
const Conversation = preload("res://scripts/ui/obsidian/conversation.gd")
var _heading: Label
var _emblem: TextureRect
var _journal := Button.new()
var _tabs: HBoxContainer
var _shortcuts: HBoxContainer
## Diario sólo de lectura; botones envían intenciones al controlador.
const Campaign := preload("res://scripts/campaign_core/campaign_catalog.gd")
const Services := preload("res://scripts/interior_core/service_catalog.gd")
const STATUS := {"locked":"Bloqueado","active":"Activo","completed":"Completado"}
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
const BRONZE := Obsidian.GOLD
var panel: PanelContainer
var _provider := Callable()
var _action := Callable()
var _sheet: VBoxContainer
var _act: OptionButton
var _notice: Label
var _scroll: ScrollContainer
var _close: Button
var _jump_dialogue: Button
var _jump_services: Button
var _history: CheckButton
var _progress_summary: ProgressBar
var _generation := 0
var _busy := false
var _sent := {}
var _snapshot := {}
var _selected := -1

func _ready() -> void:
	_ensure()

func configure(provider: Callable, action: Callable) -> void:
	if _busy:
		return
	_provider=provider
	_action=action
	_sent.clear()
	_selected=-1
	refresh()

func toggle() -> bool:
	_ensure()
	panel.visible=not panel.visible
	if panel.visible:
		_journal.set_pressed_no_signal(false)
		refresh()
		_close.grab_focus()
	return panel.visible

func _unhandled_key_input(event: InputEvent) -> void:
	if is_instance_valid(panel) and panel.visible and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		toggle()
		get_viewport().set_input_as_handled()

func _ensure() -> void:
	if is_instance_valid(panel):
		return
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=20
	panel=PanelContainer.new()
	panel.name="CampaignJournal"
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=36
	panel.offset_top=24
	panel.offset_right=-36
	panel.offset_bottom=-24
	Obsidian.mount(panel,0)
	panel.hide()
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,18)
	panel.add_child(margin)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	margin.add_child(body)
	var head := HBoxContainer.new()
	body.add_child(head)
	_emblem = Obsidian.Signs.emblem(head,"journal",38)
	var title := _label("Diario de campaña",24)
	_heading = title
	Obsidian.plaque(title,32)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_close=Button.new()
	_close.name="Close"
	_close.text="Cerrar  ·  Esc"
	_journal.toggle_mode = true
	_journal.toggled.connect(func(_state: bool):
		_generation += 1
		_render())
	head.add_child(_journal)
	head.add_child(_close)
	Obsidian.close(_close)
	_close.pressed.connect(func(): toggle())
	Obsidian.tab(_journal)
	_act=OptionButton.new()
	_act.name="Acts"
	for act in Campaign.list_acts():
		_act.add_item("Acto %d  ·  %s"%[act.id+1,act.name],act.id)
	var tabs:=HBoxContainer.new()
	_tabs = tabs
	body.add_child(tabs)
	_act.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tabs.add_child(_act)
	_history=CheckButton.new()
	_history.text="Ver todos los objetivos"
	_history.toggled.connect(func(_value):
		_generation+=1
		_render())
	tabs.add_child(_history)
	_act.item_selected.connect(_select_act)
	var shortcuts := HBoxContainer.new()
	_shortcuts = shortcuts
	body.add_child(shortcuts)
	_jump_dialogue=Button.new()
	_jump_dialogue.text="Ir al diálogo"
	shortcuts.add_child(_jump_dialogue)
	_jump_dialogue.pressed.connect(_jump.bind("Dialogue"))
	_jump_services=Button.new()
	_jump_services.text="Ir a servicios"
	shortcuts.add_child(_jump_services)
	_jump_services.pressed.connect(_jump.bind("Services"))
	_notice=_label("Sin datos de campaña",14)
	_notice.name="Notice"
	body.add_child(_notice)
	_progress_summary=ProgressBar.new()
	_progress_summary.show_percentage=false
	_progress_summary.custom_minimum_size.y=7
	body.add_child(_progress_summary)
	_scroll=ScrollContainer.new()
	_scroll.name="Scroll"
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(_scroll)
	_sheet=VBoxContainer.new()
	_sheet.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_sheet.add_theme_constant_override("separation",8)
	_scroll.add_child(_sheet)

# A host update may arrive while the guest reads a card. Never carry its
# selection over to a different objective, act, or a newly opened journal.
func refresh_visit() -> void:
	if _busy or not panel.visible: return
	var card := _sheet.find_child("FieldGuide",true,false) as FieldGuide
	var state := card.reading_state() if card!=null else {}
	var offset := _scroll.scroll_vertical
	refresh()
	if state.is_empty(): return
	card = _sheet.find_child("FieldGuide",true,false) as FieldGuide
	if card!=null and card.resume_reading(state):
		_restore_offset.call_deferred(_generation,offset)
	elif state.focus>=0:
		_close.grab_focus()

func _restore_offset(generation: int, offset: int) -> void:
	if generation==_generation and panel.visible: _scroll.scroll_vertical=offset

func refresh() -> void:
	_ensure()
	if _busy:
		return
	_generation+=1
	_snapshot={}
	if not _provider.is_valid():
		_render()
		return
	_busy=true
	var raw: Variant=_provider.call()
	_busy=false
	if _valid(raw):
		_snapshot=raw.duplicate(true)
		if _selected < 0:
			_selected=_snapshot.chapterId
	_render()

func _select_act(index: int) -> void:
	if index<0 or index>4:
		return
	_selected=index
	_generation+=1
	_render()

func _jump(id: String) -> void:
	var target := _sheet.find_child(id,true,false)
	if target is Control:
		_scroll.ensure_control_visible(target)

func _render() -> void:
	for child in _sheet.get_children():
		_sheet.remove_child(child)
		child.queue_free()
	_jump_dialogue.disabled=_snapshot.is_empty() or _snapshot.get("dialogue",{}).is_empty()
	_jump_dialogue.visible=not _jump_dialogue.disabled
	_jump_services.disabled=_snapshot.is_empty() or _snapshot.get("services",[]).is_empty()
	_jump_services.visible=not _jump_services.disabled
	var talking := _jump_services.visible or _jump_dialogue.visible
	var show_tasks := not talking or _journal.button_pressed
	_heading.text = "Diario de campaña" if show_tasks else "Conversación"
	_emblem.texture = Obsidian.Signs.tile("journal" if show_tasks else "talk")
	_journal.visible = talking
	_journal.text = "Volver a la charla" if show_tasks else "Ver diario"
	_tabs.visible = show_tasks
	_shortcuts.visible = show_tasks and talking
	_progress_summary.visible = show_tasks
	_notice.visible = show_tasks
	if _snapshot.is_empty():
		_notice.text="Datos no disponibles o inválidos"
		_progress_summary.value=0
		_act.disabled=true
		_sheet.add_child(_label("No hay un diario confiable para mostrar.",18))
		return
	_act.disabled=false
	_act.select(_selected)
	var chapter: int=_snapshot.chapterId
	_notice.text="Acto actual: %d · %s"%[chapter+1,Campaign.act(chapter).name]
	var by_id := {}
	for q in _snapshot.quests:
		by_id[q.id]=q
	var done := 0
	var active:=0
	for obj in Campaign.objectives(_selected):
		var q: Dictionary=by_id.get(obj.id,{"id":obj.id,"progress":0,"status":"locked","revision":0})
		if q.status=="completed":
			done+=1
		var box := _section(("✓ " if q.status=="completed" else ("▶ " if q.status=="active" else "· "))+obj.title+"   ·   "+STATUS[q.status])
		if q.status=="active": active+=1
		box.get_parent().visible = show_tasks and (q.status=="active" or _history.button_pressed)
		box.name="Quest_"+obj.id
		var accent := Obsidian.JADE if q.status=="completed" else (Obsidian.GOLD if q.status=="active" else Obsidian.SOFT)
		var card := box.get_parent() as PanelContainer
		var edge := Obsidian.box(Color("#071410df"),Color(accent,.75),12,0)
		edge.border_width_left = 3
		card.add_theme_stylebox_override("panel",edge)
		(box.get_child(0) as Label).add_theme_color_override("font_color",accent)
		var instructions: String = obj.description
		if q.status=="active":
			var direction := FieldGuide.Guide.order(obj,q.progress)
			if not direction.is_empty() and direction!=instructions:
				instructions = direction+"\n"+instructions if obj.kind=="talk" else direction
		box.add_child(_label(instructions,16))
		var progress := ProgressBar.new()
		progress.max_value=obj.count
		progress.value=q.progress
		progress.show_percentage=false
		progress.custom_minimum_size.y=12
		box.add_child(progress)
		box.add_child(_label("%d / %d"%[q.progress,obj.count],14))
		if q.status=="active":
			_add_action(box,"Seguir objetivo",{"kind":"track","id":q.id,"revision":q.revision})
			var field_guide := FieldGuide.new()
			box.add_child(field_guide)
			field_guide.setup(obj,_provider)
	var total:=Campaign.objectives(_selected).size()
	_notice.text+="   |   %d/%d completados · %d activos"%[done,total,active]
	_progress_summary.max_value=maxi(1,total)
	_progress_summary.value=done
	if show_tasks and active==0 and not _history.button_pressed:
		_sheet.add_child(_label("No hay objetivos activos en este acto. Marcá «Ver todos los objetivos» para consultar el resto.",16))
	if not _snapshot.dialogue.is_empty():
		var d: Dictionary=_snapshot.dialogue
		var record := Campaign.dialogue(d.id)
		var box := _section("Aviso de campaña")
		box.name="Dialogue"
		_sheet.move_child(box.get_parent(),0)
		var talk := Conversation.speaker(box,record.npcId,"Mensaje de campaña",Campaign.npc(record.npcId).name)
		for line in record.lines:
			var words := _label(line.speaker+" · "+line.text,19)
			words.add_theme_font_override("font",Obsidian.DISPLAY)
			words.add_theme_constant_override("line_spacing",3)
			talk.add_child(words)
		var choice := "close" if record.nextId.is_empty() else "next"
		_add_action(box,"Cerrar diálogo" if choice=="close" else "Continuar",{"kind":"dialogue","id":d.id,"choice":choice,"revision":d.revision})
	if not _snapshot.services.is_empty():
		var box := _section("Servicios disponibles")
		box.name="Services"
		_sheet.move_child(box.get_parent(),1 if not _snapshot.dialogue.is_empty() else 0)
		var groups := {}
		for s in _snapshot.services:
			var record := Services.get_service(s.id)
			var npc: String = record.npcId
			if not groups.has(npc):
				if npc == "tablon" and not _snapshot.dialogue.is_empty():
					groups[npc] = box
				else:
					groups[npc] = Conversation.speaker(box,npc,Conversation.greeting(npc),Campaign.npc(npc).get("name",npc))
			var card := Conversation.entry(groups[npc],record)
			if s.available:
				var label: String = {"merchant":"Ver mercancías","workshop":"Abrir taller"}.get(record.kind,"Consultar")
				if npc == "joyero": label = "Abrir joyería"
				_add_action(card,label,{"kind":"service","id":s.id,"revision":s.revision})
			else:
				card.add_child(_label("No disponible en este contexto",14))
	_scroll.scroll_vertical=0

func _section(title: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	var style := Obsidian.box(Obsidian.GLASS,Obsidian.LINE,12)
	frame.add_theme_stylebox_override("panel",style)
	_sheet.add_child(frame)
	var box := VBoxContainer.new()
	frame.add_child(box)
	var label := _label(title,20)
	label.add_theme_font_override("font",Obsidian.DISPLAY)
	label.add_theme_color_override("font_color",BRONZE)
	box.add_child(label)
	return box

func _add_action(box: VBoxContainer,text_: String,intent: Dictionary) -> void:
	var b := Button.new()
	b.name="Action_"+intent.kind+"_"+intent.id
	b.text=text_
	b.custom_minimum_size.y = 42
	if intent.kind == "dialogue" or (intent.kind == "service" and Services.get_service(intent.id).kind in ["merchant","workshop"]):
		Obsidian.action(b)
	b.disabled=not _action.is_valid() or _sent.has(_key(intent)) or _sent.size()>=512
	box.add_child(b)
	b.pressed.connect(_dispatch.bind(intent.duplicate(true),_generation))

func _dispatch(intent: Dictionary, generation: int) -> void:
	if generation!=_generation or _busy or not panel.visible or not _action.is_valid():
		return
	var key := _key(intent)
	if _sent.has(key) or _sent.size()>=512:
		return
	_busy=true
	var accepted: Variant=_action.call(intent.duplicate(true))
	_busy=false
	if typeof(accepted)==TYPE_BOOL and accepted:
		_sent[key]=true
		refresh()
		if panel.visible:
			_close.grab_focus()
	else:
		_notice.visible = true
		_notice.text="Esta acción ya no está disponible. El diario se conserva."
		# A puede pedir refresh cuando cambie su estado. Reintento explícito permitido.

static func _key(i: Dictionary) -> String:
	return "%s|%s|%s|%s"%[i.kind,i.id,i.get("choice",""),i.revision]

static func _valid(raw: Variant) -> bool:
	if not _shape(raw,["chapterId","quests","dialogue","services"]):
		return false
	if not _int(raw.chapterId,0,4) or typeof(raw.quests)!=TYPE_ARRAY or raw.quests.size()>41 or typeof(raw.services)!=TYPE_ARRAY or raw.services.size()>16 or typeof(raw.dialogue)!=TYPE_DICTIONARY:
		return false
	var objectives := {}
	for o in Campaign.all_objectives():
		objectives[o.id]=o
	var seen := {}
	for q in raw.quests:
		if not _shape(q,["id","status","progress","revision"]) or not _str(q.id,64) or not objectives.has(q.id) or seen.has(q.id):
			return false
		if not _str(q.status,16) or not STATUS.has(q.status) or not _int(q.revision,0,512):
			return false
		var count: int=objectives[q.id].count
		if not _int(q.progress,0,count):
			return false
		if (q.status=="locked" and q.progress!=0) or (q.status=="active" and q.progress>=count) or (q.status=="completed" and q.progress!=count):
			return false
		seen[q.id]=true
	if not raw.dialogue.is_empty():
		var d: Dictionary=raw.dialogue
		if not _shape(d,["id","revision"]) or not _str(d.id,64) or Campaign.dialogue(d.id).is_empty() or not _int(d.revision,0,9007199254740991):
			return false
	seen.clear()
	for s in raw.services:
		if not _shape(s,["id","available","revision"]) or not _str(s.id,64) or Services.get_service(s.id).is_empty() or seen.has(s.id) or typeof(s.available)!=TYPE_BOOL or not _int(s.revision,0,9007199254740991):
			return false
		seen[s.id]=true
	return true

static func _shape(raw: Variant,keys: Array) -> bool:
	if typeof(raw)!=TYPE_DICTIONARY or raw.size()!=keys.size():
		return false
	for k in raw:
		if typeof(k)!=TYPE_STRING or not keys.has(k):
			return false
	return true

static func _str(v: Variant,limit: int) -> bool:
	return typeof(v)==TYPE_STRING and v.length()<=limit

static func _int(v: Variant,lo: int,hi: int) -> bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi

static func _label(value: String,size_: int) -> Label:
	var label := Label.new()
	label.text=value
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",size_)
	return label
