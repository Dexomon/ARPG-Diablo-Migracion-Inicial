extends Control
## Local QA fixture; no profile, system preference, admin session or scene transition.
const Pages=preload("../../scenes/front_menu/options.tscn")
var pages=Pages.instantiate()
var fixture:={"revision":1,"status":"ready","canContinue":true,"lastCharacter":{"id":"demo","name":"Alda · DEMO","classId":"paladín","level":17,"difficultyLabel":"Normal"},"options":{"master":80,"fullscreen":false},"capabilities":{"master":true,"fullscreen":true,"admin":true}}
func _ready()->void:
	add_child(pages)
	move_child($Fixture,-1)
	pages.hide()
	$Portada.configure(fixture)
	$Portada.action_requested.connect(_route)
	pages.action_requested.connect(_route)

func _route(request:Dictionary)->void:
	if request.revision!=fixture.revision:return
	$Fixture.text="DEMO · "+str(request.kind)
	match request.kind:
		"options","help","credits":
			fixture.page=request.kind
			$Portada.hide()
			pages.show()
			pages.configure(fixture)
		"back":
			pages.hide()
			$Portada.show()
			$Portada.refresh(fixture)
		"apply_options":
			fixture.options=request["values"].duplicate(true)
			fixture.revision+=1
			pages.refresh(fixture)
		"admin":
			fixture.revision+=1
			pages.refresh(fixture)
			$Fixture.text="DEMO · solicitud de administración recibida"
