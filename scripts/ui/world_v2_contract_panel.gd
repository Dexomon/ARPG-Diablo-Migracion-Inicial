extends PanelContainer
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
## Read-only board; button emits intent and never alters progress.
signal accept_requested(id:String)
signal claim_requested(id:String)
signal close_requested
var _rows:Array[Dictionary]=[]
# Optional projection; never decides acceptance, progress or payment.
var regional_hint_provider: Callable
func _ready()->void:
	Obsidian.mount(self,18,true)
	custom_minimum_size=Vector2(480,0)
	var stack:=VBoxContainer.new()
	add_child(stack)
	var header:=Label.new()
	header.text="Tablón de contratos"
	Obsidian.heading(header,30)
	Obsidian.illustrate(header,"journal")
	stack.add_child(header)
	var note:=Label.new()
	note.text="Aceptá y cobrá objetivos en refugios. Premios sólo con economía temporal."
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(note)
	for i in range(5):
		var row:=HBoxContainer.new()
		stack.add_child(row)
		var title:=Label.new()
		title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		row.add_child(title)
		var button:=Button.new()
		button.text="Aceptar"
		Obsidian.action(button)
		row.add_child(button)
		_rows.append({"title":title,"button":button,"id":"","action":""})
		button.pressed.connect(_request.bind(i))
	var close:=Button.new()
	close.text="Cerrar"
	Obsidian.close(close)
	close.pressed.connect(func():close_requested.emit())
	stack.add_child(close)
	hide()

func _request(index:int)->void:
	if index<0 or index>=_rows.size() or not visible:return
	var row:Dictionary=_rows[index]
	if not row.button.disabled and not row.id.is_empty():
		if row.action=="claim":claim_requested.emit(row.id)
		elif row.action=="accept":accept_requested.emit(row.id)

func refresh(snapshot:Dictionary,available:bool,reward_available:bool=false)->void:
	if not is_node_ready():return
	var offers:Array=snapshot.get("offers",[])
	var hints: Dictionary = regional_hint_provider.call(offers) if available and regional_hint_provider.is_valid() else {}
	var progress:Dictionary={}
	for entry in snapshot.get("active",[]):progress[entry.id]=entry.progress
	for i in range(_rows.size()):
		var row:Dictionary=_rows[i]
		var visible_row:bool=i<offers.size()
		row.title.get_parent().visible=visible_row
		if not visible_row:
			row.id=""
			row.action=""
			row.button.disabled=true
			row.button.tooltip_text=""
			row.title.tooltip_text=""
			continue
		var offer:Dictionary=offers[i]
		row.id=offer.id
		var target:String=offer.target
		var description:="Derrotá enemigos: "+target
		if offer.kind=="activity":description="Derrotá enemigos en "+str({"crypt":"Cripta","ruins":"Ruinas","caverns":"Cavernas"}.get(target,target))
		var accepted:bool=progress.has(offer.id)
		var amount:int=progress.get(offer.id,0)
		var claimed:bool=offer.id in snapshot.get("claimed",[])
		var complete:bool=accepted and amount==offer.goal
		var prize:String={"gold":"Oro + materiales","materials":"Oro + materiales","item":"Pieza","xp":"XP (60% del umbral)"}.get(offer.rewardKind,"No disponible")
		row.title.text="%s · %d/%d · %s"%[description,offer.goal if claimed else amount,offer.goal,prize]
		var hint: String = "" if claimed or complete else hints.get(offer.id,"")
		if not hint.is_empty():
			row.title.text += "\nSin ruta regional por ahora"
		row.title.tooltip_text = hint
		row.button.tooltip_text = hint
		row.action="claim" if complete and reward_available else ("accept" if not accepted and not claimed else "")
		row.button.disabled=not available or row.action.is_empty()
		row.button.text="Cobrado" if claimed else ("Cobrar" if row.action=="claim" else ("Completado" if complete else ("En curso" if accepted else "Aceptar")))
		_rows[i]=row
