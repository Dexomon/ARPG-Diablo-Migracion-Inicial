extends RefCounted
## Paired conversations. The second question is answered from the actual
## map, without disclosing undiscovered gates, enemies or objectives.
const World = preload("res://scripts/world_core/world_catalog.gd")
const FIRES := [
	["El fuego de los arrieros",
		["Arriera","Mis mulas se negaron a cruzar. Cuando fui a mirar, encontré una punta de lanza entre las piedras.","¿Vas a seguir viaje?","En cuanto amanezca. Si caminás delante de las mulas, te siguen. Si tirás de ellas, te quedás acá hasta el invierno."],
		["Talabartero","La arriera dice que trae tres mulas. Lo que trae son tres monturas rotas y una bolsa de hebillas.","¿Qué estás cosiendo?","Una correa de repuesto. Si se rompe la primera, la segunda evita que toda la carga le caiga encima al animal."]],
	["La olla de cobre",
		["Cocinera","Si venís por el guiso, llegaste temprano. Si venís por el olor, llegaste justo.","¿Qué lleva la olla?","Raíces dulces y un puñado de sal. Antes llevaba carne, pero mi compañero juró que ya estaba hecha."],
		["Leñador","Me toca mantener el fuego hasta el relevo. Quedate si querés, sobran troncos para sentarse.","¿Y la carne del guiso?","Estaba hecha. La probé dos veces para estar seguro. Mejor no le digas nada."]],
	["El correo de las brasas",
		["Mensajera","Tengo una carta sin destinatario. Cada vez que pregunto por el sello, alguien me manda más lejos.","¿Cómo es el sello?","Una golondrina con una llave en el pico. El lacre está gastado de tanto pasar de mano en mano."],
		["Escribiente","Acá copiamos mensajes a la luz del fuego. La tinta se espesa con el frío.","¿Conocés la golondrina?","La usaban los correos para marcar las cartas que debían volver a su origen. Creo que mi compañera extraña el camino."]],
	["El descanso de los canteros",
		["Cantera","Acercá las manos al fuego. Estamos esperando que se enfríen las cuñas.","¿Qué encontraste en la piedra?","Huellas de cincel debajo de la costra. Alguien trabajó ese bloque mucho antes que nosotros."],
		["Aprendiz","Anoche escuché tres golpes del otro lado de la roca. Hoy me toca vigilar.","¿Volvieron a sonar?","Al amanecer. Mi maestra dice que es la piedra al enfriarse, pero la piedra nunca antes había contestado."]]
]
const NEWS := [
	"Los pájaros del bosque dejan de cantar antes de que oigamos las pisadas.",
	"Tapamos la boca de los cántaros. La ceniza se mete hasta en las costuras.",
	"Guardamos las botas junto al fuego. Ayer hubo que romper el hielo de los cordones.",
	"El viento atraviesa las murallas y hace sonar las bisagras de las puertas caídas.",
	"Acá dormimos por turnos. A veces el resplandor del fondo se confunde con el alba."
]

static func conversation(zone: String, camp: Dictionary, seat: int) -> Dictionary:
	var pair: Array = FIRES[camp.kind]
	var line: Array = pair[seat+1]
	return {"phase":"camp","title":pair[0],"speaker":line[0],"text":line[1],
		"question":line[2],"answer":line[3],"news":NEWS[int(zone.right(1))],
		"place":World.display_name(zone),"steps":camp.steps}
