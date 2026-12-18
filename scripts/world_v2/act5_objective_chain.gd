extends RefCounted
const Routes = preload("res://scripts/world_v2/act1_objective_chain_itinerary.gd")
const BRIEFS := [
	"Consultá con Elira el parte de la última expedición",
	"Observá el pulso de la grieta desde la atalaya",
	"Buscá en los tejados la luz del grupo perdido",
	"Seguí el rastro de obsidiana en el patio",
	"Leé las marcas del último descenso en el pilar",
	"Comprobá el silencio del campamento profundo",
	"Marcá el arco que oscurece el camino de vuelta",
	"Cotejá la inscripción con la advertencia de la capitana",
	"Identificá los registros intactos en el sótano",
	"Indicá a los supervivientes la salida del abismo",
	"Verificá la caída del guardián del umbral interior",
	"Presentá el parte final de los cinco actos"
]

static func chapter() -> Array:
	return Routes.build(4,BRIEFS,"NPC-001")
