extends SceneTree
const Bench = preload("res://scripts/integration_c/c125_build_bench.gd")
const EXPECTED := "res://tests/integration_qa_v2/c125_expected.json.txt"
var failures := 0
var checks := 0

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 12: push_error(description)

func compare(got: Variant, wanted: Variant, path: String) -> void:
	if wanted is Dictionary:
		if not got is Dictionary or got.size() != wanted.size():
			check(false, path + " shape")
			return
		for key in wanted:
			compare(got.get(key), wanted[key], path + "/" + key)
	elif wanted is float or wanted is int:
		var tolerance := 1e-9 * maxf(1.0, absf(wanted))
		check((got is float or got is int) and is_finite(got) and absf(got - wanted) <= tolerance,
			"%s actual=%s expected=%s" % [path, got, wanted])
	else:
		check(got == wanted, path + " identity")

func _initialize() -> void:
	var bench := Bench.new()
	check(bench.sample("guerrero", 10).is_empty(), "requires assembled project")
	if not bench.enable():
		push_error("C125 requires Loot and Balance in the assembled project")
		quit(1)
		return
	for level in [-1, 0, 1, 10.5, 71, INF, NAN, "35", true]:
		check(bench.sample("guerrero", level).is_empty(), "invalid level")
	check(bench.sample("otra", 10).is_empty(), "invalid class")
	for bad in [NAN, INF, -1, true, "10", null]:
		check(Bench.differences({"health":1}, {"health":bad}).is_empty(), "bad metric")
	check(Bench.differences({"dps":1}, {"armor":1}).is_empty(), "different keys")
	var rows := bench.matrix()
	check(rows.size() == 21 and rows == bench.matrix(), "repeatability")
	var lines := FileAccess.get_file_as_string(EXPECTED).split("\n", false)
	if lines.size() != 21 or rows.size() != 21:
		push_error("C125 incomplete matrix")
		quit(1)
		return
	for i in rows.size():
		var row: Dictionary = rows[i]
		var label := "%s/%d" % [row.cls, row.level]
		var oracle: Variant = JSON.parse_string(lines[i])
		compare(row, oracle, label)
		check(row.before.size() == 37, label + " coverage")
		for key in row.before:
			check(row.after[key] - row.before[key] == row.delta[key], label + " exact " + key)
		check(row.ordinals.size() == 7 and row.ordinals.arma != row.spareOrdinal, label + " gear")
		print("C125 ", JSON.stringify(row, "", true, true))
	rows[0].before.dps = -1.0
	check(bench.sample("guerrero", 10).before.dps > 0, "input isolation")
	print("C125 checks=", checks, " failures=", failures)
	quit(int(failures > 0))
