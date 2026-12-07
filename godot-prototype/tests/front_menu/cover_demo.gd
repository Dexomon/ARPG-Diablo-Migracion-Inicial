extends Control
func _ready()->void:
	$Portada.configure({"revision":1,"status":"ready","canContinue":true,"lastCharacter":{"id":"demo","name":"Alda · DEMO","classId":"paladín","level":17,"difficultyLabel":"Normal"},"options":{"master":80,"fullscreen":false},"capabilities":{"master":true,"fullscreen":true}})
	$Portada.action_requested.connect(func(r):$Fixture.text="DEMO · intención "+r.kind)
