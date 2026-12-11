extends SceneTree
const MapView=preload("res://scripts/presentation_v2/playtest_qa_round2/map_safe.gd")
const SkillView=preload("res://scripts/presentation_v2/playtest_qa_round2/polish_safe.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var failed:=0
	var map:=MapView.new()
	root.add_child(map)
	for width in [240.0,320.0,480.0,960.0]:
		var legend:=map.legend_lines(width)
		for line in legend.lines:
			if ThemeDB.fallback_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,legend.fontSize).x>width-16: failed+=1
	map.free()
	var v:=SkillView.new()
	root.add_child(v)
	v.preset("large_text")
	# Find a real non-priority row, using existing table rather than inventing a skill.
	var first:Dictionary={}
	var other:Dictionary={}
	for row in v._priority_rows.values():
		if not row.operations.is_empty(): first=row; break
	for key in v._table._data.get("entries",{}):
		if v._priority_rows.has(key): continue
		var parts:=String(key).split("|")
		var row:=v._table.lookup(parts[0],int(parts[1]))
		if not row.is_empty() and not row.operations.is_empty():
			other={"skillId":parts[0],"runeIndex":int(parts[1])}
			break
	if first.is_empty() or other.is_empty(): failed+=1
	else:
		var event:={"confirmed":true,"id":"first","skillId":first.skillId,"runeIndex":int(first.runeIndex),"operationIndex":0,"nowMs":0,"position":Vector3.ZERO,"direction":Vector3.FORWARD,"durationMs":100,"radius":1.0,"phase":"effect"}
		if not v.consume(event).get("visual",false): failed+=1
		var old_index:=-1
		for i in range(v._feedback._slots.size()):
			if v._feedback._slots[i].id=="first": old_index=i
		if old_index<0: failed+=1
		else:
			v.advance(200)
			event.merge({"id":"next","skillId":other.skillId,"runeIndex":other.runeIndex,"nowMs":200},true)
			if not v.consume(event).get("visual",false): failed+=1
			var s:Dictionary=v._feedback._slots[old_index]
			if s.id!="next" or s.label.font_size!=42 or s.label.modulate!=Color.WHITE: failed+=1
	v.clear()
	v.free()
	print("ROUND2_CORRECTIONS failed=",failed)
	quit(0 if failed==0 else 1)
