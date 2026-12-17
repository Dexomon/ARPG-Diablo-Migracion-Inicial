extends SceneTree
const Index = preload("res://scripts/integration/population_trail_index.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _cell(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x/6.0),floori(pos.z/6.0))

func _row(pos: Vector3, archetype: String) -> Dictionary:
	return {"pos":pos,"spawn":{"archetype":archetype}}

func _oracle(groups: Dictionary, archetype: String = "") -> Dictionary:
	var cells := {}
	for rows in groups.values():
		for row in rows:
			if archetype.is_empty() or row.spawn.archetype == archetype:
				cells[_cell(row.pos)] = true
	return cells

func _compare(index: Index, groups: Dictionary) -> void:
	for archetype in ["","normal","élite","jefe","resistente","no-existe"]:
		check(index.cells(archetype) == _oracle(groups,archetype),"parity "+archetype)
	var copy := index.cells()
	copy.clear()
	check(index.cells() == _oracle(groups),"copy isolation")

func _initialize() -> void:
	var index := Index.new()
	var groups := {}
	for n in range(120):
		var rows := []
		for i in range(15):
			var archetype: String = ["normal","élite","jefe","resistente"][(n+i)%4]
			rows.append(_row(Vector3(float((n+i)%9-4)*6,0,float((n+i*2)%7-3)*6),archetype))
		var key := str(n)
		index.add_group(key,rows,_cell)
		groups[key] = rows.duplicate(true)
		# Mutation made by successful formation must not move the index.
		rows[0].pos = Vector3(900,0,900)
		_compare(index,groups)
	for n in range(0,120,2):
		index.remove_group(str(n))
		groups.erase(str(n))
		_compare(index,groups)
	index.remove_group("missing")
	_compare(index,groups)
	for n in range(1,120,2):
		index.remove_group(str(n))
		groups.erase(str(n))
		_compare(index,groups)
	check(index.cells().is_empty(),"empty after activation")
	index.add_group("reset",[_row(Vector3.ZERO,"normal")],_cell)
	index.clear()
	check(index.cells().is_empty() and index.cells("normal").is_empty(),"clean rebuild")
	index.add_group("reset",[_row(Vector3.ZERO,"élite")],_cell)
	check(index.cells("normal").is_empty() and index.cells("élite").has(Vector2i.ZERO),"new region")
	print("POPULATION_TRAIL_INDEX ",checks-failures,"/",checks)
	quit(1 if failures else 0)
