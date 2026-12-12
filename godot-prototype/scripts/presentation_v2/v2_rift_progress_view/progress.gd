extends VBoxContainer
const STATES={"active":"En curso","won":"Completada","failed":"Fallida"}
var _bar:=ProgressBar.new()
var _summary:=Label.new()
var _timer:=Label.new()
static func project(s:Dictionary,confirmed:bool)->Dictionary:
	if not confirmed or s.get("version")!="edran-rift-1" or not s.get("context") is Dictionary or s.context.get("activityType") not in ["rift","extreme_rift"]:return {}
	var u=s.get("progressUnits")
	if not u is int or u<0 or u>1000 or not s.get("guardianReady") is bool or s.guardianReady!=(u==1000) or not s.get("guardianId") is String or not STATES.has(s.get("state")):return {}
	if not s.get("remainingMs") is int or s.remainingMs<0 or not s.get("elapsedMs") is int or s.elapsedMs<0:return {}
	if s.state=="won" and (not s.guardianReady or s.guardianId.is_empty()):return {}
	if not s.guardianId.is_empty() and not s.guardianReady:return {}
	var extreme:bool=s.context.activityType=="extreme_rift"
	var reason=s.get("reason","")
	if reason not in ["","guardian","timeout","abandon","player_defeated"]:return {}
	return {"progress":u,"guardian":"Registrado" if not s.guardianId.is_empty() else ("Disponible" if s.guardianReady else "Pendiente"),"state":STATES[s.state],"reason":reason,"timerMs":s.remainingMs if extreme else null,"elapsedMs":s.elapsedMs}
func _ready()->void:
	_bar.max_value=1000
	_bar.show_percentage=false
	add_child(_summary);add_child(_bar);add_child(_timer)
	hide()
func refresh(snapshot:Dictionary,confirmed:bool)->void:
	var row:=project(snapshot,confirmed)
	visible=not row.is_empty()
	if row.is_empty():return
	_bar.value=row.progress
	_summary.text="%d / 1000 · Guardián: %s · %s"%[row.progress,row.guardian,row.state]
	if not row.reason.is_empty():_summary.text+=" · "+str({"guardian":"Guardián derrotado","timeout":"Tiempo agotado","abandon":"Abandonada","player_defeated":"Personaje derrotado"}.get(row.reason,""))
	_timer.visible=row.timerMs!=null
	if row.timerMs!=null:
		var sec:=ceili(float(row.timerMs)/1000.0)
		_timer.text="Tiempo restante: %02d:%02d"%[int(sec/60),sec%60]
