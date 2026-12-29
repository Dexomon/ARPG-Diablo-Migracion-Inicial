extends CanvasLayer
## Mount C's existing view on A's modal router and validated workshop authority.
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const MerchantView=preload("res://scripts/merchant_view_v2/merchant_view.gd")
const Gear=preload("res://scripts/ui/obsidian/gear_art.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
var vendor := "mercader"
var _title: Label
var authority
var character_id: String
var allowed: Callable
var compare_provider:Callable
var panel: PanelContainer
var _view: MerchantView
var _status: Label

func _ready() -> void:
	layer=6
	panel=Style.panel(self)
	panel.theme=Service.theme()
	# No outer ScrollContainer: the transaction footer stays visible.
	panel.clip_contents=true
	panel.offset_left=12
	panel.offset_right=-12
	panel.offset_top=12
	panel.offset_bottom=-12
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",6)
	panel.add_child(body)
	var header:=HBoxContainer.new()
	body.add_child(header)
	var badge:=TextureRect.new()
	badge.texture=Gear.tile("arma")
	badge.custom_minimum_size=Vector2(36,36)
	badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header.add_child(badge)
	_title=Style.label(header,"Mercader",Service.GOLD,22)
	Style.Jade.plaque(_title,32)
	_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var close:=Button.new()
	close.text="Cerrar · Esc"
	Style.Jade.close(close)
	close.pressed.connect(panel.hide)
	header.add_child(close)
	_view=MerchantView.new()
	_view.stock_source=authority
	_view.compare_provider=compare_provider
	_view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(_view)
	_view.action_requested.connect(_trade)
	var footer:=HBoxContainer.new()
	body.add_child(footer)
	_status=Style.label(footer,"",Style.MUTED,14)
	_status.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var refresh_button:=Button.new()
	refresh_button.text="Actualizar cotización"
	refresh_button.pressed.connect(func(): _refresh())
	footer.add_child(refresh_button)
	Style.focus_when_open(panel,_view._tabs[0])
	panel.hide()

func _contact() -> bool:
	return allowed.is_valid() and bool(allowed.call())

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	if not _contact() or not _refresh(): return
	_status.text=""
	panel.show()

func _refresh() -> bool:
	if not _contact(): return false
	var model: Dictionary=authority.merchant_snapshot(character_id,Time.get_ticks_msec(),vendor)
	if model.is_empty() or model.merchantId != vendor: return false
	_title.text = vendor.capitalize()
	if _view.data.get("merchantId") != vendor:
		_view.data.clear()
	if _view.data.is_empty():
		return _view.configure(model,func(): return Time.get_ticks_msec(),func(): return authority.merchant_receipt())
	return _view.refresh(model)

func _trade(request: Dictionary) -> void:
	if not panel.visible or not _contact() or _view.data.get("merchantId") != vendor:
		panel.hide()
		return
	var result: Dictionary=authority.merchant_execute(character_id,request,Time.get_ticks_msec())
	_refresh()
	if result.is_empty():
		Style.set_feedback(_status,"Operación rechazada. Revisá la cotización actual.",false,true)
	else:
		Style.set_feedback(_status,"Operación confirmada · %d oro."%result.gold,true)
