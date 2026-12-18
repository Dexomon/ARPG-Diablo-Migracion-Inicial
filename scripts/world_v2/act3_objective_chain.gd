extends RefCounted
const Routes = preload("res://scripts/world_v2/act1_objective_chain_itinerary.gd")
const BRIEFS := [
	"Consultá con Kaldor las señales del deshielo",
	"Ubicá el primer poste por encima del ventisquero",
	"Buscá el banderín de los guías en el tejado",
	"Reuní las marcas de evacuación del refugio",
	"Medí la grieta a la altura del pilar helado",
	"Rastreá al relevo de montaña hasta el campamento",
	"Compará el arco con la silueta de la cornisa",
	"Leé el aviso de avalancha grabado en hielo",
	"Inspeccioná el depósito de mantas de la expedición",
	"Trazá una senda de vuelta para el último relevo",
	"Confirmá que cayó el guardián de la cumbre",
	"Devolvé las señales al puesto de guías"
]

static func chapter() -> Array:
	return Routes.build(2,BRIEFS,"NPC-023")
