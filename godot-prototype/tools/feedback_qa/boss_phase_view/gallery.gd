extends Control
const View=preload("res://scripts/presentation_v2/boss_phase_view/phase_view.gd")
func _ready()->void:
	var stack:=VBoxContainer.new()
	add_child(stack)
	stack.position=Vector2(24,24)
	var temp:=View.new()
	add_child(temp)
	var rows:=temp.catalog()
	temp.free()
	for row in rows:
		var v:=View.new()
		stack.add_child(v)
		var actor:="fixture/"+row.id
		v.configure(row.id,actor,true)
		v.consume({"id":actor+"/boss/1/warning","kind":"warning","mechanicId":row.skill,"shape":row.shape,"atMs":0,"dueMs":int(row.warningMs),"phase":0,"count":int(row.count)},true)
		v.advance(int(row.warningMs*.4))
