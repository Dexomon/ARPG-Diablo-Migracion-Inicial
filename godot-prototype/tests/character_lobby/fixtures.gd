extends RefCounted
## Isolated fixture. These are NOT player saves or authoritative IDs.
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
static func classes() -> Array:
	var rows:Array=[]
	for row in Catalog.all():
		row.description=Catalog.Classes.definition(row.id).description
		rows.append(row)
	return rows
static func character(i:int,cls:String,state:String="saved") -> Dictionary:
	return {"id":"fixture-%03d"%i,"name":"Prueba %02d"%i,"classId":cls,"level":1+i,"paragon":i,"difficultyLabel":"Normal","status":state,"appearance":{}}
static func roster(count:int=7) -> Array:
	var rows:Array=[]
	for i in count:
		rows.append(character(i,Catalog.Classes.IDS[i%7],"blocked" if i==2 else ("unavailable" if i==4 else "saved")))
	return rows
static func model(count:int=7,selected:int=0,revision:int=1,preview:bool=true) -> Dictionary:
	var rows:=roster(count)
	return {"revision":revision,"mode":"select","characters":rows,"selectedId":rows[selected].id if selected>=0 and selected<count else "","classes":classes(),"capabilities":{"preview3d":preview,"reducedMotion":false,"canCreate":true,"canEnter":true},"status":"ready"}

static func creation(revision:int=1, count:int=2, selected:int=0) -> Dictionary:
	var m:=model(count,selected,revision,true)
	m.mode="create"
	m.capabilities.difficultyIndices=[0,1,2,3]
	return m
