extends RefCounted
const Routes = preload("res://scripts/world_v2/act1_objective_chain_itinerary.gd")
const BRIEFS := [
	"Pedile a Naelia el plano de la ruta de las resinas",
	"Izá la señal junto al camino anegado",
	"Cotejá las iniciales del tejado con el plano",
	"Localizá a la familia que dejó su casa al crecer el río",
	"Leé el nivel del agua en el pilar de la gruta",
	"Reconstruí el turno de los mineros aislados",
	"Marcá el arco por el que pasaban sus carretas",
	"Compará la piedra votiva con la marca de las carretas",
	"Buscá el último barril seco en el depósito",
	"Señalá el camino a las familias rezagadas",
	"Confirmá la caída del guardián que bloquea el vado",
	"Devolvé el plano corregido en el pueblo"
]

static func chapter() -> Array:
	return Routes.build(0,BRIEFS,"NPC-003")
