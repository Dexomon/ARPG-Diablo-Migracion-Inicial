extends CanvasLayer
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Graph = preload("res://scripts/ui/passive_graph_view.gd")
var authority
var panel: PanelContainer
var _graph_view
var _nodes: Dictionary = {}
var _region_selector: OptionButton
var _scroll: ScrollContainer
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
	Style.label(header,"L / Esc · cerrar",Style.MUTED)
	_balance = Style.label(frame,"",Style.GOOD,18)
	Style.label(frame,"Piloto: 120 nodos · 7 raíces · 9 disciplinas. Los efectos de combate todavía no están activos.",Style.MUTED,14)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	_region_selector = OptionButton.new()
	_region_selector.custom_minimum_size.y = 44
	left.add_child(_region_selector)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	left.add_child(_scroll)
	_graph_view = Graph.new()
	_scroll.add_child(_graph_view)
	var graph: Dictionary = authority.graph()
	for n in graph.nodes: _nodes[n.id] = n
	_graph_view.configure(graph)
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
	_allocate = Style.button(right,"Asignar ruta",_buy)
	_refund = Style.button(right,"Reembolsar nodo",_remove)
	_plan = Style.button(right,"Marcar objetivo",_mark)
	_masteries = VBoxContainer.new()
	right.add_child(_masteries)
	_reset = Style.button(right,"Reiniciar asignaciones",_request_reset)
	_message = Style.label(right,"",Style.ACCENT,14)
	Style.label(frame,"Verde: asignado · oro: ruta sugerida · violeta: objetivo · N notable / E especialización / J engarce / M maestría / K clave",Style.MUTED,13)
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
	_region_selector.select(region-1)
	_jump.call_deferred(region)

func _jump(region: int) -> void:
	var pos: Vector2 = _graph_view._regions.get(region,Vector2.ZERO)
	_scroll.scroll_horizontal = int(pos.x)
	_scroll.scroll_vertical = int(pos.y)

func _select(id: String) -> void:
	if not _nodes.has(id): return
	_target = id
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_message.text = ""
	_refresh()

func _refresh_if_visible() -> void:
	if panel.visible: _refresh()

func _refresh() -> void:
	var state: Dictionary = authority.snapshot()
	_revision = state.revision
	var funds: Dictionary = authority.balance()
	_balance.text = "%d disponibles  ·  %d usados  ·  %d por nivel | Paragon independiente" % [funds.remaining,funds.spent,state.earned.size()]
	var node: Dictionary = _nodes[_target]
	var owned: bool = _target in state.allocated
	var root: bool = node.has("root")
	var quote: Dictionary = {} if root or owned else authority.quote(_target)
	var path: Array = quote.get("path",[])
	_graph_view.update_state(state,_target,path)
	_detail.text = "%s\n%s · %s\nCoste: %d" % [node.label,node.discipline,node.kind,node.cost]
	if root: _route.text = "Tu raíz gratuita." if node.root == state.cls else "Raíz de otra clase. No se compra."
	elif owned: _route.text = "Asignado. Se puede reembolsar si no desconecta otras compras."
	elif quote.is_empty(): _route.text = "Sin ruta válida."
	else:
		var names: Array = path.map(func(id):return _nodes[id].label)
		_route.text = "Ruta · %d puntos%s\n%s" % [quote.cost," (saldo insuficiente)" if not quote.affordable else ""," → ".join(names)]
	_allocate.disabled = root or owned or path.is_empty() or not quote.get("affordable",false)
	_allocate.text = "Asignar ruta (%d)" % quote.cost if not quote.is_empty() else "Asignar ruta"
	_refund.disabled = not owned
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
		_reset_pending = true
		_reset.text = "Confirmar reinicio"
		_message.text = "Reembolsa todas las compras y elecciones; conserva puntos y objetivos."
		return
	_reset_pending = false
	_reset.text = "Reiniciar asignaciones"
	_result(authority.reset(_revision),"Asignaciones reiniciadas.")
