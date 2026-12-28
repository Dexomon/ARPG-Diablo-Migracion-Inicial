extends CanvasLayer
const NodeDetails=preload("res://scripts/atlas_tooltips/node_details.gd")
var _node_details=NodeDetails.new()
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Graph = preload("res://scripts/ui/passive_graph_view.gd")
const Delta = preload("res://scripts/integration_c/c118_atlas_delta.gd")
var authority
var evaluate_sources: Callable
var _comparison: Label
var panel: PanelContainer
var _graph_view
var _nodes: Dictionary = {}
var _region_selector: OptionButton
var _search:LineEdit
var _matches:OptionButton
var _home:Button
var _legend:Label
var _close:Button
var _balance: Label
var _detail: Label
var _route: Label
var _message: Label
var _allocate: Button
var _refund: Button
var _plan: Button
var _reset: Button
var _masteries: VBoxContainer
var _target := ""
var _revision := -1
var _reset_pending := false

func _ready() -> void:
	layer = 10
	panel = Style.panel(self)
	var frame := VBoxContainer.new()
	panel.add_child(frame)
	var header := HBoxContainer.new()
	frame.add_child(header)
	var heading := Style.label(header,"Atlas de Disciplinas",Style.ACCENT,24)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_close=Style.button(header,"Cerrar · Esc",panel.hide)
	_close.size_flags_horizontal=Control.SIZE_SHRINK_END
	_balance = Style.label(frame,"",Style.GOOD,18)
	Style.label(frame,"Arrastrá para explorar · Rueda para acercar · Seleccionar no gasta puntos",Style.MUTED,14)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	_region_selector = OptionButton.new()
	_region_selector.custom_minimum_size.y = 44
	var nav:=HBoxContainer.new()
	left.add_child(nav)
	_region_selector.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_region_selector.clip_text = true
	_region_selector.fit_to_longest_item = false
	nav.add_child(_region_selector)
	_home=Style.button(nav,"Mi raíz",_own_root)
	_home.size_flags_horizontal=Control.SIZE_SHRINK_END
	var search_row:=HBoxContainer.new()
	left.add_child(search_row)
	_search=LineEdit.new()
	_search.placeholder_text="Buscar nodo"
	_search.max_length=60
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	search_row.add_child(_search)
	_matches=OptionButton.new()
	_matches.custom_minimum_size.x=160
	_matches.clip_text=true
	_matches.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	search_row.add_child(_matches)
	_search.text_changed.connect(_search_nodes)
	_matches.item_selected.connect(_focus_match)
	_search.text_submitted.connect(func(_value): 
		if _matches.item_count>0 and not _matches.disabled: _focus_match(0))
	_graph_view = Graph.new()
	left.add_child(_graph_view)
	for pair in [["−",_graph_view.zoom_by.bind(.8)],["+",_graph_view.zoom_by.bind(1.25)],["Todo",_graph_view.fit_all]]:
		var control := Style.button(nav,pair[0],pair[1])
		control.size_flags_horizontal = Control.SIZE_SHRINK_END
		control.custom_minimum_size.x = 40
	var graph: Dictionary = authority.graph()
	for n in graph.nodes: _nodes[n.id] = n
	_graph_view.configure(graph)
	_node_details.configure(authority)
	_graph_view.details_provider=_node_details
	_graph_view.selected.connect(_select)
	for region in graph.regions:
		_region_selector.add_item(str(_nodes[region.nodeIds[0]].discipline),region.id)
	_region_selector.item_selected.connect(func(index): _jump(_region_selector.get_item_id(index)))
	var details := ScrollContainer.new()
	details.custom_minimum_size.x = 280
	details.follow_focus = true
	columns.add_child(details)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.custom_minimum_size.x = 258
	details.add_child(right)
	_detail = Style.label(right,"",Style.INK,17)
	_route = Style.label(right,"",Style.MUTED,14)
	_comparison = Style.label(right,"",Style.GOOD,14)
	_comparison.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_allocate = Style.button(right,"Asignar ruta",_buy)
	Style.Jade.action(_allocate)
	_refund = Style.button(right,"Reembolsar nodo",_remove)
	_plan = Style.button(right,"Marcar objetivo",_mark)
	_masteries = VBoxContainer.new()
	right.add_child(_masteries)
	_reset = Style.button(right,"Reiniciar asignaciones",_request_reset)
	_message = Style.label(right,"",Style.ACCENT,14)
	_legend=Style.label(frame,"✓ Asignado · Oro: ruta prevista · Violeta: objetivo · Corona: raíz de clase",Style.MUTED,13)
	_search_nodes("")
	authority.changed.connect(_refresh_if_visible)
	panel.hide()
	Style.focus_when_open(panel,_region_selector)

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	authority.sync()
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_message.text = ""
	var state: Dictionary = authority.snapshot()
	if _target.is_empty(): _target = authority.graph().roots[state.cls]
	panel.show()
	_refresh()
	var region: int = _nodes[_target].region
	_region_selector.select(_region_selector.get_item_index(region))
	_graph_view.fit_all.call_deferred()

func _search_nodes(value:String)->void:
	_matches.clear()
	var query:=value.strip_edges().to_lower()
	if not query.is_empty():
		for id in _nodes:
			var node:Dictionary=_nodes[id]
			if (str(node.label)+" "+str(node.discipline)+" "+id).to_lower().contains(query):
				_matches.add_item("%s · %s"%[node.label,node.discipline])
				_matches.set_item_metadata(_matches.item_count-1,id)
	_matches.disabled=_matches.item_count==0
	if _matches.disabled: _matches.add_item("Sin coincidencias" if not query.is_empty() else "Resultados")
	else: _matches.select(0)

func _focus_match(index:int)->void:
	if _matches.disabled or index<0 or index>=_matches.item_count: return
	_focus_node(str(_matches.get_item_metadata(index)))

func _own_root()->void:
	_focus_node(authority.graph().roots[authority.snapshot().cls])

func _focus_node(id:String)->void:
	if not _nodes.has(id): return
	_select(id)
	_graph_view.center_on(_graph_view._positions[id])

func _jump(region: int) -> void:
	if _graph_view._regions.has(region):
		_graph_view.center_on(_graph_view._regions[region])

func _select(id: String) -> void:
	if not _nodes.has(id): return
	_target = id
	_region_selector.select(_region_selector.get_item_index(_nodes[id].region))
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_message.text = ""
	_refresh()

func _refresh_if_visible() -> void:
	if panel.visible:
		_reset_pending = false
		_reset.text = "Reiniciar asignaciones"
		_message.text = ""
		_refresh()

func _refresh() -> void:
	var state: Dictionary = authority.snapshot()
	_revision = state.revision
	var funds: Dictionary = authority.balance()
	_balance.text = "%d puntos disponibles  ·  %d usados  ·  %d obtenidos" % [funds.remaining,funds.spent,state.earned.size()]
	_balance.tooltip_text = "Un punto por nivel, incluido el primero. Paragón se asigna por separado."
	var node: Dictionary = _nodes[_target]
	var owned: bool = _target in state.allocated
	var root: bool = node.has("root")
	var quote: Dictionary = {} if root or owned else authority.quote(_target)
	var path: Array = quote.get("path",[])
	_graph_view.update_state(state,_target,path)
	_detail.text = "%s\n%s · %s\nCoste: %d" % [node.label,node.discipline,node.kind,node.cost]
	var info:Dictionary=_node_details.describe(_target)
	if not info.is_empty():_detail.text+="\n"+info.effects+"\n"+info.requirement
	var preview := {}
	if owned or quote.get("affordable", false):
		preview = authority.preview_change(_target, _revision, "refund" if owned else "route")
	_comparison.text = ""
	_comparison.visible = not preview.is_empty()
	if _comparison.visible:
		_comparison.text = _summary(preview, "Al reembolsar" if owned else "Al asignar la ruta")
	_route.tooltip_text=""
	if root: _route.text = "Tu raíz gratuita." if node.root == state.cls else "Raíz de otra clase. No se compra."
	elif owned:
		_route.text = "Asignado." if not preview.is_empty() else "Necesario para otra asignación o maestría. Retirala primero."
	elif quote.is_empty(): _route.text = "Sin ruta válida."
	else:
		var names: Array = path.map(func(id):return _nodes[id].label)
		_route.text = "Ruta · %d puntos%s"%[quote.cost," (faltan puntos)" if not quote.affordable else ""]
		_route.tooltip_text=" → ".join(names)
		_route.mouse_filter=Control.MOUSE_FILTER_PASS
	_allocate.disabled = root or owned or preview.is_empty()
	_allocate.text = "Asignar ruta (%d)" % quote.cost if not quote.is_empty() else "Asignar ruta"
	_refund.disabled = not owned or preview.is_empty()
	_reset.disabled = state.allocated.is_empty()
	_plan.disabled = root
	_plan.text = "Quitar objetivo" if _target in state.plan else "Marcar objetivo"
	for child in _masteries.get_children():
		_masteries.remove_child(child)
		child.queue_free()
	if node.kind == "engarce":
		Style.label(_masteries,"Joyas del Atlas aún no obtenibles.",Style.MUTED,14)
	if node.kind == "maestría":
		Style.label(_masteries,"Requisitos: "+", ".join(node.requirements.map(func(id):return _nodes[id].label)),Style.MUTED,14)
		var ready: bool = owned and node.requirements.all(func(id):return id in state.allocated)
		var chosen := ""
		for pair in state.masteries:
			if pair[0] == _target: chosen = pair[1]
		for choice in node.options:
			var b := Style.button(_masteries,("✓ " if choice == chosen else "")+choice,func(): _choose(choice))
			b.disabled = not ready
		if not chosen.is_empty(): Style.button(_masteries,"Retirar elección",func():_choose(null))

func _summary(preview: Dictionary, title: String) -> String:
	var line := "%s · saldo %d" % [title, preview.balance.remaining]
	if not evaluate_sources.is_valid(): return line
	var before: Dictionary = evaluate_sources.call(authority.contributions())
	var after: Dictionary = evaluate_sources.call(preview.sources)
	return line + "\n" + Delta.compare(before, after)

func _result(ok: bool, success: String) -> void:
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_message.text = success if ok else "Operación rechazada: saldo, conexión o requisitos. Sin cambios."
	_refresh()

func _buy() -> void:
	_result(authority.allocate_route(_target,_revision),"Ruta asignada.")
func _remove() -> void:
	_result(authority.refund(_target,_revision),"Nodo reembolsado.")
func _mark() -> void:
	_result(authority.toggle_plan(_target,_revision),"Plan actualizado.")
func _choose(choice: Variant) -> void:
	_result(authority.choose_mastery(_target,choice,_revision),"Maestría actualizada.")
func _request_reset() -> void:
	if not _reset_pending:
		var preview: Dictionary = authority.preview_change("", _revision, "reset")
		if preview.is_empty(): return
		_comparison.visible = true
		_comparison.text = _summary(preview, "Al reiniciar")
		_reset_pending = true
		_reset.text = "Confirmar reinicio"
		_message.text = "Reembolsa todas las compras y elecciones; conserva puntos y objetivos."
		return
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_result(authority.reset(_revision),"Asignaciones reiniciadas.")
