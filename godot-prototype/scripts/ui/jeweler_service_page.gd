extends VBoxContainer
## Operation-specific jeweler page; authoritative quote + synchronous commit.
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const Symbols=preload("res://scripts/ui/obsidian/gear_art.gd")
var authority
var inventory
var operation:String
var items:ItemList
var detail:Label
var confirm:Button
var message:Label
var _selection:Dictionary={}
var _symbols=Symbols.new()
func _ready()->void:
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=SIZE_EXPAND_FILL
	add_child(columns)
	var left:=Style.section(columns,"Gemas disponibles" if operation=="combine" else "Piezas y engarces")
	items=Style.list(left,1,300)
	Service.grid(items,3,108)
	items.item_selected.connect(_select)
	var right:=Style.section(columns,"Resultado")
	detail=Style.label(right,"Elegí una opción.")
	message=Style.label(right,"",Style.MUTED,14)
	confirm=Style.button(right,{"combine":"Combinar gemas","remove":"Extraer gema","add":"Añadir engarce"}[operation],_commit)
	Style.Jade.action(confirm)
	confirm.disabled=true
func _row(label:String,icon:Texture2D,fields:Dictionary,description:String)->void:
	var idx:=items.add_item(label,icon)
	items.set_item_metadata(idx,{"fields":fields,"description":description})
	items.set_item_tooltip(idx,description)
func refresh()->void:
	items.clear()
	_selection.clear()
	confirm.disabled=true
	detail.text="Elegí una opción."
	message.text=""
	var state:Dictionary=authority.snapshot()
	if state.is_empty():return
	if operation=="combine":
		var groups:Dictionary={}
		for gem in state.shop.loose:
			if gem.kind!="ordinary" or gem.rank>=10:continue
			var key:String="%s/%d"%[gem.type,gem.rank]
			if not groups.has(key):groups[key]={"gem":gem,"ids":[]}
			groups[key].ids.append(gem.id)
		var keys:Array=groups.keys()
		keys.sort()
		for key in keys:
			var g:Dictionary=groups[key]
			var gem:Dictionary=g.gem
			_row("%s R%d · %d/3"%[gem.type.capitalize(),gem.rank,g.ids.size()],_symbols.gem_icon(gem),{"gemIds":g.ids.slice(0,3)},"%s rango %d → rango %d\nDisponibles: %d · Necesarias: 3"%[gem.type.capitalize(),gem.rank,gem.rank+1,g.ids.size()])
	else:
		for wrapper in state.shop.items:
			var original:Dictionary=wrapper.original
			if inventory.is_stashed(original.id):continue
			var icon:Texture2D=_symbols.item_icon(original,authority.identity(original))
			var worn:bool=inventory.equipment().get(original.slot,{}).get("id")==original.id
			var title:String=("EQUIPADO · " if worn else "Mochila · ")+inventory.label_for(original)
			if operation=="add":
				_row(title,icon,{"itemId":original.id,"method":"materials"},"%s\nEngarces: %d / %d"%[title,wrapper.sockets.size(),original.maxSockets])
			else:
				for index in wrapper.sockets.size():
					var gem:Variant=wrapper.sockets[index]
					if gem==null:continue
					_row("%s · %d"%[gem.type.capitalize(),gem.rank],_symbols.gem_icon(gem),{"itemId":original.id,"index":index},"%s\nHueco %d · recuperar %s R%d"%[title,index+1,gem.type.capitalize(),gem.rank])
	if items.item_count==0:detail.text="No hay opciones disponibles."
func _select(index:int)->void:
	_selection.clear()
	confirm.disabled=true
	var row:Dictionary=items.get_item_metadata(index)
	var q:Dictionary=authority.quote(operation,row.fields)
	detail.text=row.description
	if q.is_empty():
		message.text="No disponible: revisá gemas, huecos y materiales."
		return
	var state:Dictionary=authority.snapshot()
	var amounts:=PackedStringArray()
	var allowed:=true
	for key in q.get("cost",{}):
		var need:int=q.cost[key]
		var owned:int=state.shop.wallet.get(key,0)
		amounts.append("%s: %d / %d"%[{"gold":"Oro","dust":"Polvo","weapon":"Catalizador arma","armor":"Catalizador armadura","jewelry":"Catalizador joyería","universal":"Catalizador universal"}.get(key,key),owned,need])
		if owned<need:allowed=false
	message.text="Sin coste" if amounts.is_empty() else "\n".join(amounts)
	if not allowed:return
	_selection={"fields":row.fields.duplicate(true),"quote":q.duplicate(true)}
	confirm.disabled=false
func _commit()->void:
	if _selection.is_empty() or not is_visible_in_tree():return
	var pending:=_selection.duplicate(true)
	_selection.clear()
	confirm.disabled=true
	if authority.quote(operation,pending.fields)!=pending.quote:
		refresh()
		message.text="La cotización cambió. Elegí otra vez."
		return
	var result:Dictionary=authority.execute(operation,pending.fields)
	refresh()
	message.text="Operación realizada." if not result.is_empty() else "Operación rechazada. No se modificaron las gemas."
