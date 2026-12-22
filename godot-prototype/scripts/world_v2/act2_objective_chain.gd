extends RefCounted
const Routes = preload("res://scripts/world_v2/act1_objective_chain_itinerary.gd")
const BRIEFS := [
	"Consultá con Brena el reparto de harina de las aldeas",
	"Seguí las señales de la caravana bajo la ceniza",
	"Contá las techumbres de la aldea sin abastecer",
	"Registrá la petición de los salineros en el patio",
	"Examiná la ceniza en las marcas de la cantera",
	"Comprobá el paso hacia el turno de excavación",
	"Localizá el arco que reclama la Liga de los Derroteros",
	"Leé en el altar el pacto de la Red de Refugios",
	"Contrastá los sellos de los dos grupos en la bodega",
	"Indicá una parada común para los convoyes rivales",
	"Verificá la derrota de la guardiana del paso",
	"Presentá las dos peticiones a la intendencia"
]

static func chapter() -> Array:
	return Routes.build(1,BRIEFS,"NPC-005")
