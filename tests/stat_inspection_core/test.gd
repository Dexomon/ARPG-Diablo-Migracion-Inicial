extends SceneTree
const R = preload("../../scripts/stat_inspection_core/stat_report.gd")
const Stats = preload("../../scripts/progression/stats.gd")
var errors := 0
func check(v: bool) -> void:
	if not v:
		errors += 1
func _initialize() -> void:
	for cls in ["guerrero","arcanista","paladín","asesino","cazador","nigromante","monje"]:
		var progression := {"level":70,"paragonRank":0}
		var p := Stats.new().evaluate(cls,progression)
		check(not p.is_empty())
		var source := {"stat":"str","category":"gema","source":"demo","id":"gema/demo","value":1}
		p.contributions = [source,source]
		p.gemContributions = [source]
		var original := p.duplicate(true)
		var report := R.report(p,progression)
		check(report.warnings.size() == 1)
		for g in report.groups:
			for row in g.rows:
				if row.id == "str":
					check(row.contributions.size() == 1)
				if row.source.begins_with("effective."):
					check(row.value == p.effective.get(row.id))
		var next := p.duplicate(true)
		next.effective.health += 11
		next.effective.armor = INF
		next.effective.dodge = "0"
		check(R.report(next,{}).warnings.size() == 3)
		for delta in R.compare(p,next):
			if delta.id == "health": check(delta.delta == 11)
			if delta.id in ["armor","dodge","resource"]: check(delta.delta == null)
		check(p == original)
	print("stat inspection failures=",errors)
	quit(int(errors != 0))
