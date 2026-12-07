extends "board_panel.gd"
var clock_line:Label

func setup()->void:
	super.setup()
	heading.text="Informe de expedición"

func valid_model(v:Dictionary)->bool:
	if not super.valid_model(v) or not v.get("resultRunId") is String:return false
	for key in ["largeText","highContrast"]:
		if not v.get(key,false) is bool:return false
	for o in v.offers:
		if o.context.runId!=v.resultRunId:continue
		if o.status=="offered" or Catalog.entry_quote(o.context).is_empty():return false
		var contract:bool=o.context.activityType=="contract"
		var limit:int=o.offer.goal if contract else 1000
		if o.progress>limit or (o.status in ["won","claimed"] and o.progress!=limit):return false
		var entry:=Catalog.entry_quote(o.context)
		if entry.receiptId not in v.receipts:return false
		if o.has("deadlineMs") and (not o.deadlineMs is int or o.deadlineMs<0 or o.deadlineMs>9007199254740991):return false
		if o.status=="active" and entry.timeLimitMs>0 and not o.has("deadlineMs"):return false
		var receipt:String="contract-result/"+str(o.offer.id) if contract else "activity-result/"+str(o.context.runId)
		if o.status in ["won","claimed"] and o.get("claimReceipt")!=receipt:return false
		if (receipt in v.receipts)!=(o.status=="claimed"):return false
		if o.has("paidText") and (not o.paidText is String or o.paidText.length()>256 or o.status!="claimed"):return false
		if o.status=="failed" and o.get("failureReason") not in ["abandon","player_defeated","timeout"]:return false
		return true
	return false

func _line(text:String)->Label:
	var line:=Label.new()
	line.text=text
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if data.get("largeText",false):line.add_theme_font_size_override("font_size",22)
	if data.get("highContrast",false):line.add_theme_color_override("font_color",Color.WHITE)
	rows.add_child(line)
	return line

func draw_rows()->void:
	for o in data.offers:
		if o.context.runId!=data.resultRunId:continue
		var state:String={"active":"En curso","won":"Completada","claimed":"Completada","failed":"Fallida"}[o.status]
		if o.status=="failed" and o.failureReason=="abandon":state="Abandonada"
		_line("%s · %s" % [Catalog.get_type(o.context.activityType).name,state])
		_line(objective(o))
		var goal:int=o.offer.goal if o.context.activityType=="contract" else 1000
		var bar:=ProgressBar.new()
		bar.max_value=goal
		bar.value=o.progress
		rows.add_child(bar)
		_line("Progreso: %d / %d" % [o.progress,goal])
		clock_line=_line("")
		update_clock(data)
		if o.status=="claimed":_line("Entrega registrada · "+str(o.get("paidText",o.claimReceipt)))
		elif o.status=="won":_line("Premio pendiente de entrega")
		elif o.status=="failed":_line("Cierre: "+{"timeout":"Tiempo agotado","abandon":"Abandono","player_defeated":"Derrota"}[o.failureReason])
		var kind:="claim" if o.status=="won" else "abandon"
		var cmd:=intent(o,kind)
		if not cmd.is_empty():
			var label:="Solicitar entrega" if kind=="claim" else "Abandonar actividad"
			button(rows,label,choose.bind(cmd,label+" · "+str(o.context.runId)))
		if not data.get("error","").is_empty():detail.text=data.error

func update_clock(current:Dictionary)->void:
	if not is_instance_valid(clock_line):return
	for o in current.offers:
		if o.context.runId==current.resultRunId:
			var timed:bool=o.status=="active" and o.has("deadlineMs")
			clock_line.visible=timed or current.paused
			var text:="En pausa" if current.paused else ""
			if timed:
				var remaining:int=ceili(maxi(0,o.deadlineMs-current.nowMs)/1000.0)
				text+=(" · " if current.paused else "")+"Tiempo restante: %d:%02d" % [remaining/60,remaining%60]
			clock_line.text=text
			return
