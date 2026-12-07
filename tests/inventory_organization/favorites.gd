extends SceneTree
const Organization=preload("../../scripts/inventory_organization/organization_panel.gd")
const F=Organization.Favorites
var panel:=Organization.new()
var view:Dictionary
var checks:=0
var errors:=0
func ck(ok:bool,label:String)->void:
	checks+=1
	if not ok:errors+=1;push_error(label)
func mock_action(cmd:Dictionary)->bool:
	var next:=F.commit(view.favorites,view,F.quote(view.favorites,view,cmd))
	if next.is_empty():return false
	view.favorites=next
	view.revision+=1
	return true
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var first:={"ownerId":"p","id":"instancia-B","name":"Corona","quality":"ordinaria","rarity":"épico","ilvl":42,"affixes":[],"slot":"casco","equipped":false,"rulesVersion":"2.0-007D.1"}
	var second:=first.duplicate(true)
	second.id="instancia-A"
	view={"characterId":"p","revision":1,"atRefuge":true,"capacity":24,"inventory":[first,second],"stash":[],"filter":Organization.Adapter.Filter.default_filter(),"favorites":F.empty("p")}
	root.add_child(panel)
	panel.configure(func():return view,mock_action)
	panel.toggle()
	var cmd:={"kind":"favorite","characterId":"p","itemId":first.id,"revision":1,"favoriteRevision":0,"value":true}
	var q:=F.quote(view.favorites,view,cmd)
	ck(q.allowed,"quote")
	for size in [Vector2i(960,540),Vector2i(1280,720)]:
		root.size=size;await process_frame;await process_frame
		ck(panel.panel.size.x<=size.x and panel.cancel.has_focus(),"layout y foco")
	panel.choose(cmd,"");panel.submit()
	ck(view.favorites.ids==[first.id] and view.inventory[0].id==first.id,"sólo favorito, orden original")
	ck(F.commit(view.favorites,view,q).is_empty(),"replay")
	ck(F.restore(JSON.parse_string(JSON.stringify(view.favorites)),view)==view.favorites,"roundtrip")
	var destructive:={"kind":"salvage","itemId":first.id,"characterId":"p","revision":2,"favoriteRevision":1}
	for op in F.PROTECTED_ACTIONS:
		destructive.kind=op
		destructive.itemId=first.id
		ck(not F.guard(view.favorites,view,destructive).allowed,"protegido "+op)
		destructive.itemId=second.id
		ck(F.guard(view.favorites,view,destructive).allowed,"homónimo "+op)
	var original:=view.duplicate(true)
	for ids in [[first.id,first.id],["ajena"],[1],null]:
		var bad:Dictionary=view.favorites.duplicate(true)
		bad.ids=ids
		ck(not F.guard(bad,view,destructive).allowed,"perfil corrupto")
	for rev in [-1,1.5,INF,9007199254740992]:
		var bad:Dictionary=view.favorites.duplicate(true)
		bad.revision=rev
		ck(F.restore(bad,view).is_empty(),"revision")
	destructive.characterId="otro"
	ck(not F.guard(view.favorites,view,destructive).allowed and view==original,"rechazo atómico")
	print("favoritos ",checks-errors,"/",checks);quit(int(errors!=0))
