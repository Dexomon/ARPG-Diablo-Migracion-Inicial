extends SceneTree
const View=preload("res://scripts/presentation_v2/map_presentation/map_view.gd")
func _initialize()->void:
	var v:=View.new()
	root.add_child(v)
	var d:={"confirmed":true,"visitId":"fixture","revision":1,"mode":"world","markers":[{"id":"a","discovered":true,"kind":"gate","label":"A","position":Vector2(.2,.3)},{"id":"hidden","discovered":false},{"id":"secret","discovered":true,"secret":true}],"routes":[{"from":"a","to":"hidden","discovered":true},{"from":"a","to":"secret","discovered":true}]}
	var failed:=0
	if not v.configure(d): failed+=1
	var p:Dictionary=v.inspection().model
	if p.markers.size()!=1 or not p.routes.is_empty(): failed+=1
	if v.configure(d): failed+=1
	for z in View.ZOOMS:
		if not v.set_view(z,Vector2(.5,.5),true): failed+=1
	v.clear()
	v.free()
	print("MAP_PRESENTATION failed=",failed)
	quit(0 if failed==0 else 1)
