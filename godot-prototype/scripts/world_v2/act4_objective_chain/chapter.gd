extends RefCounted
const Routes = preload("res://scripts/world_v2/act1_objective_chain/itinerary.gd")
const BRIEFS := [
	"Pedile a Mera el croquis de las esclusas",
	"Contrastá el nivel del canal con la torre del puente",
	"Localizá la vibración del vacío en los tejados",
	"Preguntá en el patio qué compuerta se abrió primero",
	"Registrá los golpes en el pilar de inspección",
	"Reconocé el campamento de los operarios",
	"Identificá el arco que desvía el agua hacia la muralla",
	"Buscá el sello del maestro de obra entre las ruinas",
	"Comprobá si la filtración alcanzó el depósito",
	"Señalá el paso de vuelta para los artesanos",
	"Confirmá la derrota del guardián del conducto",
	"Entregá el croquis en el tablón de servicio"
]

static func chapter() -> Array:
	return Routes.build(3,BRIEFS,"NPC-022")
