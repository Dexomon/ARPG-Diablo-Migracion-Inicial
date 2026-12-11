extends SceneTree
# Standalone opt-in process-frame diagnostic for a disposable project.
const Collector=preload("res://scripts/presentation_v2/frame_pacing_diagnostics/collector.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if "--edran-frame-pacing" not in args:
		print("Not run: explicit --edran-frame-pacing required")
		quit(2)
		return
	var limit:=120 if "--full" in args else 30
	for count in [0,32,64,128,256]:
		var stage:=Node3D.new()
		root.add_child(stage)
		var mesh:=BoxMesh.new()
		var mat:=StandardMaterial3D.new()
		for i in range(count):
			var n:=MeshInstance3D.new()
			n.mesh=mesh
			n.material_override=mat
			n.position=Vector3(i%16,0,floori(i/16.0))
			stage.add_child(n)
		var c:=Collector.new()
		c.begin(true,"empty" if count==0 else str(count),20,limit)
		while c.active():
			await process_frame
			if not c.observe():break
		var report:=c.report()
		report["fixture"]="shared BoxMesh/StandardMaterial3D nodes; no camera/combat/real world"
		report["configuredNodes"]=count
		print(JSON.stringify(report))
		stage.free()
		await process_frame
		if not report.completed:
			quit(1)
			return
	quit()
