extends RefCounted
const Audit=preload("res://scripts/presentation_v2/v2_runtime_parity_audit/audit.gd")
## interaction() is supplied by A, never called or executed here.
static func project(s:Dictionary,current_run:String,interaction:String,return_confirmed:bool)->Dictionary:
	if current_run.is_empty() or not Audit.inspect("dungeon",s).compatible or s.runId!=current_run or not s.layout is Dictionary:return {}
	if not s.remaining is int or s.remaining<0 or not s.completed is bool or not s.exitUnlocked is bool or s.pendingSpawnIds.size()!=s.remaining:return {}
	var seen:Dictionary={}
	for id in s.pendingSpawnIds+s.defeatedSpawnIds:
		if not id is String or id.is_empty() or seen.has(id):return {}
		seen[id]=true
	if not s.layout.get("spawns") is Array or s.layout.spawns.size()!=seen.size():return {}
	for row in s.layout.spawns:
		if not row is Dictionary or not seen.has(row.get("id")):return {}
	if s.exitUnlocked!=(s.remaining==0 and not s.completed):return {}
	if interaction not in ["","complete","locked","abandon"]:return {}
	if interaction=="complete" and not s.exitUnlocked:return {}
	if interaction=="locked" and s.exitUnlocked:return {}
	var title:=str({"crypt":"Cripta","ruins":"Ruinas","caverns":"Cavernas"}.get(s.layout.get("activityId"),"Expedición subterránea"))
	var caption:="Explorá la mazmorra"
	if s.completed:caption="Completada"
	elif interaction=="locked":caption="Salida sellada · quedan amenazas"
	elif return_confirmed and interaction=="complete":caption="E · Completar y regresar"
	elif return_confirmed and interaction=="abandon":caption="E · Abandonar y regresar"
	elif s.exitUnlocked:caption="Salida desbloqueada"
	return {"runId":current_run,"title":title,"remaining":s.remaining,"defeated":s.defeatedSpawnIds.size(),"total":seen.size(),"exitUnlocked":s.exitUnlocked,"completed":s.completed,"caption":caption,"returnConfirmed":return_confirmed,"rewardText":"Expedición temporal · sin premios"}
