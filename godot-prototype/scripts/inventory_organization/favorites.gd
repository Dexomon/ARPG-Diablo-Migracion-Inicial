extends RefCounted
## Authoritative caller supplies a coherent, verified StashView projection.
const Adapter = preload("../stash_view/stash_adapter.gd")
const MAX_REV := 9007199254740991
const PROTECTED_ACTIONS := ["salvage","extract","ascend","transmute","reforge"]
const VERSION := "edran-favorites-1"

static func empty(character_id: String)->Dictionary:
	if character_id.strip_edges().is_empty() or character_id.length()>1024:return {}
	return {"schema":VERSION,"characterId":character_id,"revision":0,"ids":[]}

static func _revision(value:Variant)->bool:
	return (value is int or value is float) and is_finite(value) and value>=0 and value<=MAX_REV and floor(value)==value

static func restore(state: Dictionary, view: Dictionary)->Dictionary:
	var model:=Adapter.authority(view)
	if model.is_empty() or state.size()!=4 or state.get("schema")!=VERSION or state.get("characterId")!=view.characterId or not _revision(state.get("revision")) or not state.get("ids") is Array or state.ids.size()>227:
		return {}
	var owned:Array=model.a.bagIds+model.a.stashIds+model.a.equippedIds
	var ids:Array[String]=[]
	for id in state.ids:
		if not id is String or id in ids or id not in owned:return {}
		ids.append(id)
	ids.sort()
	return {"schema":VERSION,"characterId":view.characterId,"revision":int(state.revision),"ids":ids}

static func _request(state:Dictionary,view:Dictionary,cmd:Dictionary)->String:
	if state.is_empty():return "Perfil de favoritos inválido"
	if cmd.get("characterId")!=view.characterId or not cmd.get("revision") is int or cmd.revision!=view.revision or not cmd.get("favoriteRevision") is int or cmd.favoriteRevision!=state.revision:return "Revisión o personaje obsoleto"
	if cmd.get("itemId") is String:
		for field in ["inventory","stash"]:
			for piece in view[field]:
				if piece.id==cmd.itemId:return ""
	return "Instancia sin propiedad verificada"

static func quote(state:Dictionary,view:Dictionary,cmd:Dictionary)->Dictionary:
	var checked:=restore(state,view)
	var reason:=_request(checked,view,cmd)
	if reason.is_empty() and (cmd.size()!=6 or cmd.get("kind")!="favorite" or not cmd.get("value") is bool or checked.revision>=MAX_REV or ((cmd.itemId in checked.ids)==cmd.value)):
		reason="Cambio de favorito inválido o ya realizado"
	return {"allowed":reason.is_empty(),"reason":reason,"command":cmd.duplicate(true) if reason.is_empty() else {}}

static func commit(state:Dictionary,view:Dictionary,proposal:Dictionary)->Dictionary:
	if not proposal.get("command") is Dictionary:return {}
	var cmd:Dictionary=proposal.command
	var fresh:=quote(state,view,cmd)
	if not fresh.allowed or fresh!=proposal:return {}
	var next:=restore(state,view)
	if cmd.value:next.ids.append(cmd.itemId)
	else:next.ids.erase(cmd.itemId)
	next.ids.sort()
	next.revision+=1
	return next

static func guard(state:Dictionary,view:Dictionary,cmd:Dictionary)->Dictionary:
	var checked:=restore(state,view)
	var reason:=_request(checked,view,cmd)
	if reason.is_empty():
		if cmd.get("kind") not in PROTECTED_ACTIONS:reason="Operación no cubierta"
		elif cmd.itemId in checked.ids:reason="Pieza marcada como favorita"
	return {"allowed":reason.is_empty(),"reason":reason}
