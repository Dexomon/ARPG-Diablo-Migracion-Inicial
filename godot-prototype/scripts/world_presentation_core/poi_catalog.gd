extends RefCounted
const World = preload("res://scripts/world_core/world_catalog.gd")
const ENTRIES := {
	"hub": [["arrival","landmark","Refugio","Punto de orientación del asentamiento.","WORLD_API; 01H-campana (propuesta)"]],
	"interior": [["service","service","Servicio local","Lugar donde consultar los servicios declarados.","WORLD_API; INT"]],
	"field": [["camp","encounter","Campamento","Referencia visual de un encuentro de campo.","loadZone; OB/Q.mk"],
		["waypoint","landmark","Hito de ruta","Señal propuesta de orientación, no viaje rápido.","loadZone; propuesta"],
		["event","event","Lugar de incidente","Marcador candidato de evento; sin ejecución.","genEvents; EVT"]],
	"cave": [["chest","landmark","Rincón de cueva","Referencia al cofre histórico, no concede botín.","loadZone; CH"],
		["event","event","Lugar de incidente","Marcador candidato de evento.","genEvents; EVT"]],
	"house": [["chest","landmark","Estancia abandonada","Referencia al rincón de exploración, no cofre activo.","loadZone; CH"]],
	"lair": [["boss","encounter","Guarida","Referencia del encuentro jefe técnico.","loadZone; BOSSES"]],
	"ruins": [["chest","landmark","Vestigios","Punto de reconocimiento de las ruinas.","loadZone; CH"],
		["event","event","Lugar de incidente","Marcador candidato de evento.","genEvents; EVT"]],
	"mine": [["chest","landmark","Rincón minero","Referencia de exploración de mina.","loadZone; CH"],
		["event","event","Lugar de incidente","Marcador candidato de evento.","genEvents; EVT"]],
	"basement": [["chest","landmark","Sótano","Referencia de exploración del sótano.","loadZone; CH"]]
}

static func list_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var zone := World.get_zone(zone_id)
	if zone.is_empty(): return out
	for row in ENTRIES.get(zone.kind, []):
		out.append({"id":"poi/" + zone_id + "/" + row[0],"zoneId":zone_id,
			"kind":row[1],"name":row[2],"description":row[3],"source":row[4]})
	for to in World.list_neighbors(zone_id):
		var dest := World.get_zone(to)
		out.append({"id":"poi/" + zone_id + "/gate/" + to,"zoneId":zone_id,
			"kind":"gate","name":"Paso · " + dest.name,"description":"Referencia del paso existente a " + to + ".",
			"source":"WORLD_API:" + World.get_gate(zone_id,to).id})
	return out
