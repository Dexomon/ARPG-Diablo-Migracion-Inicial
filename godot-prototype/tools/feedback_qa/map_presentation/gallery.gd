extends "res://scripts/presentation_v2/map_presentation/map_view.gd"
func _ready()->void:
	super._ready()
	var rows:Array=[]
	for i in range(KINDS.size()):
		rows.append({"id":str(i),"kind":KINDS[i],"discovered":true,"label":KINDS[i]+" (muestra)","position":Vector2(.2+.3*(i%3),.25+.5*floori(float(i)/3))})
	configure({"confirmed":true,"visitId":"gallery","revision":1,"mode":"world","markers":rows,"routes":[{"from":"0","to":"1","discovered":true,"points":[rows[0].position,rows[1].position]}]})
