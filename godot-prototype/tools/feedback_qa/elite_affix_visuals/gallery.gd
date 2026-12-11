extends Node3D
const View=preload("res://scripts/presentation_v2/elite_affix_visuals/affix_view.gd")
func _ready()->void:
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(12,18,20)
	cam.look_at(Vector3(8,0,6))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=26
	cam.current=true
	var view:=View.new()
	add_child(view)
	var entries:Array=[]
	for row in view.catalog():
		if entries.size()==8: break
		var i:=entries.size()
		var d:={"confirmed":true,"id":"sample/"+str(i),"affixId":row.id,"position":Vector3(i%4*5,0,floori(float(i)/4)*6),"state":"warning","remainingMs":750}
		if row.shape=="circle": d.radius=1.5
		entries.append(d)
	view.consume({"confirmed":true,"visitId":"gallery","revision":1,"entries":entries})
