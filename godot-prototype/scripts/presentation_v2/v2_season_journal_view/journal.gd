extends VBoxContainer
const Catalog=preload("res://scripts/endgame_core/endgame_catalog.gd")
static func project(state:Dictionary,confirmed:bool,confirmed_claimable:Array=[])->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	if not confirmed or state.get("version")!="edran-endgame-1" or not state.get("progress") is Dictionary or not state.get("claimed") is Dictionary or not state.get("periodId") is String:return out
	for o in Catalog.list_objectives():
		var progress=state.progress.get(o.id,0)
		if not progress is int or progress<0 or progress>o.threshold:return []
		var claimed=state.claimed.get(o.id)
		if claimed!=null and (not claimed is String or claimed.is_empty() or progress!=o.threshold):return []
		var status:="En progreso"
		if claimed!=null:status="Reclamación confirmada"
		elif progress==o.threshold:status="Reclamable según proveedor" if o.id in confirmed_claimable else "Objetivo completo"
		var scale:float=100.0 if o.kind=="season_score" else 1.0
		out.append({"id":o.id,"description":o.description,"kind":o.kind,"value":progress/scale,"target":o.threshold/scale,"status":status,"period":state.periodId,"minLevel":o.minLevel})
	return out
func refresh(state:Dictionary,confirmed:bool,confirmed_claimable:Array=[])->void:
	for n in get_children():remove_child(n);n.queue_free()
	var rows:=project(state,confirmed,confirmed_claimable)
	if rows.is_empty():return
	var header:=Label.new();header.text="Diario de temporada · "+rows[0].period;add_child(header)
	for row in rows:
		var l:=Label.new();l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.text="%s · %s · Nivel mínimo %d"%[row.description,row.status,row.minLevel];add_child(l)
		var b:=ProgressBar.new();b.max_value=row.target;b.value=row.value;b.show_percentage=false;b.tooltip_text="%.2f / %.2f"%[row.value,row.target];add_child(b)
