extends "../stash_view/stash_view.gd"
const Favorites = preload("favorites.gd")
var slot := OptionButton.new()
var order := OptionButton.new()

func setup()->void:
	super.setup()
	slot.add_item("Todas las ranuras")
	for id in Adapter.Filter.SLOTS:slot.add_item(id)
	controls.add_child(slot)
	order.add_item("Por nombre")
	order.add_item("Por nivel de objeto")
	controls.add_child(order)
	for control in [slot,order]:control.item_selected.connect(func(_i):refresh())

func valid_model(v:Dictionary)->bool:
	return v.get("favorites") is Dictionary and not Favorites.restore(v.favorites,v).is_empty()

func draw_rows()->void:
	var model:=Adapter.authority(data)
	for field in ["inventory","stash"]:
		var header:=Label.new()
		header.text=("Mochila %d/%d" % [model.a.bagIds.size(),data.capacity]) if field=="inventory" else ("Alijo %d/%d" % [model.a.stashIds.size(),Adapter.Stash.STASH_CAPACITY])
		rows.add_child(header)
		var items:Array=data[field].duplicate()
		items.sort_custom(_before)
		for item in items:
			var title:=str(item.get("name",item.id))
			if not Adapter.Filter.matches(item,data.filter) or (not search.text.is_empty() and not title.to_lower().contains(search.text.to_lower())):continue
			if rarity.selected>0 and rarity.get_item_text(rarity.selected)!=item.rarity:continue
			if slot.selected>0 and slot.get_item_text(slot.selected)!=item.slot:continue
			var line:=HBoxContainer.new()
			rows.add_child(line)
			var marked:bool=item.id in data.favorites.ids
			var label:=Label.new()
			label.text="%s · %s · %s%s" % [title,item.rarity,item.slot," · Favorito" if marked else ""]
			label.tooltip_text=item.id
			label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			line.add_child(label)
			var cmd:={"kind":"favorite","characterId":owner_id,"itemId":item.id,"value":not marked,"revision":data.revision,"favoriteRevision":int(data.favorites.revision)}
			button(line,"Desmarcar" if marked else "Favorito",choose.bind(cmd,title+" · "+item.id))
			var origin:="bag" if field=="inventory" else "stash"
			var move:=Adapter.plan(data,item.id,origin)
			var msg:String=title+" · "+item.id
			if move.is_empty():
				msg=Adapter.Stash.quote_move(model.state,{"from":origin,"to":"stash" if origin=="bag" else "bag","itemId":item.id,"revision":data.revision},model.a).reason
			button(line,"Mover" if not move.is_empty() else "Ver bloqueo",choose.bind(move,msg))

func _before(a:Dictionary,b:Dictionary)->bool:
	if order.selected==1 and a.ilvl!=b.ilvl:return a.ilvl>b.ilvl
	var cmp:=str(a.get("name",a.id)).nocasecmp_to(str(b.get("name",b.id)))
	return cmp<0 if cmp!=0 else a.id<b.id
