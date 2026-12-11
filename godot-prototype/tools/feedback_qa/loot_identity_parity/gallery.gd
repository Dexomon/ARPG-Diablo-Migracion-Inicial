extends Node3D
const Kit=preload("res://scripts/presentation_v2/loot_identity_parity/loot_parity.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(12,23,25)
	cam.look_at(Vector3(11,0,9))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=32
	cam.current=true
	var rows:Array=[]
	for i in range(120):
		var slot:="arma" if i%3==0 else ("casco" if i%3==1 else "anillo")
		var identity:Dictionary={"unique":{"id":"juramento","slot":"arma"}} if i%3==0 else ({"set":{"setId":"astros","slot":"casco"}} if i%3==1 else {})
		rows.append({"confirmed":true,"id":"sample/"+str(i),"baseId":"mandoble" if slot=="arma" else slot,"slot":slot,"rarity":"legendario","quality":"ordinaria","state":"available","displayName":"Muestra "+str(i),"position":Vector3(i%12*1.7,0,floori(float(i)/12)*1.7),"identity":identity})
	var p:=kit.plan({"confirmed":true,"visitId":"gallery","revision":1,"viewOrigin":Vector3(10,0,8),"entries":rows})
	for r in p.get("rows",[]):
		var sprite:=Sprite3D.new()
		sprite.texture=r.texture
		sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sprite.pixel_size=.009
		sprite.position=r.position+Vector3.UP*.65
		add_child(sprite)
		var label:=Label3D.new()
		label.text=r.label
		label.position=r.position+Vector3.UP*1.1
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)
