extends "res://scripts/presentation_v2/quest_event_feedback/quest_feedback.gd"
func _ready()->void:
	super._ready()
	var rows:Array=[]
	for state in STATES:
		rows.append({"id":"example/"+state,"visible":true,"title":"Encargo de muestra","state":state,"kind":"objective","steps":[{"id":"sample","visible":true,"label":"Objetivo ilustrativo","current":1,"target":3}]})
	configure({"confirmed":true,"visitId":"gallery","revision":1,"fixture":true,"entries":rows})
