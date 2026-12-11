extends Node3D
const Kit=preload("res://scripts/presentation_v2/dungeon_art_variants/dungeon_art.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(31,48,49)
	cam.look_at(Vector3(12,0,30))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=80
	cam.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-55,-35,0)
	var rows:=kit.catalog()
	for i in range(rows.size()):
		var points:Array=[]
		for j in range(6):
			var x:=float(j)*5
			points.append({"id":"sample/"+str(j),"kind":Kit.KINDS[j],"position":Vector3(x,0,0),"mount":Rect2(x-2,-2,4,4),"quarterTurns":0,"confirmed":true})
		var stage:=kit.build(rows[i].id,points,[])
		if stage==null: continue
		add_child(stage)
		stage.position.z=i*4
		var label:=Label3D.new()
		stage.add_child(label)
		label.text=rows[i].theme
		label.position=Vector3(-4,2,0)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
