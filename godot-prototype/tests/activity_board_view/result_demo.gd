extends "res://scripts/activity_board_view/results.gd"
const Fixture=preload("fixture.gd")
func _ready()->void:
	super._ready()
	var m:=Fixture.model()
	var o:Dictionary=m.offers[1]
	m.resultRunId=o.context.runId
	m.capabilities={"claim":true}
	m.receipts=["activity-entry/"+str(o.context.runId)]
	o.status="won"
	o.progress=1000
	o.claimReceipt="activity-result/"+str(o.context.runId)
	configure(m)
	ui.heading.text="DEMO · Resultado de fisura"
