# GODOT-108C · Seguimiento de objetivo por visita

C proporciona `scripts/integration_c/c108_objective.gd`. El adaptador recibe la variante elegida por la campaña, el DungeonRun nuevo, los perfiles de DungeonBridge y la vista en preparación. Conserva una referencia a la autoridad y referencias débiles a los nodos. Nunca se serializa.

1. `configure(id: String, visit: String, run: DungeonRun, profiles: Dictionary, zone: Node3D) -> bool` acepta una única visita inicial, con objetivo de guardián o limpieza. Usa el contexto congelado de la sesión. Rechaza reliquias, sesiones ajenas, progreso previo y perfiles inconsistentes.
2. `register_actor(enemy: Enemy, id: String) -> bool` asocia el objeto vivo a su aparición tras incorporarlo a la zona. La identidad incluye zona, referencia, rol de jefe, perfil exacto, ID de visita, de aparición y de recompensa.
3. `accepts(enemy: Enemy, id: String, run: DungeonRun) -> bool` exige la misma instancia vinculada, muerta, y la misma autoridad. La arena registra entonces una baja por el camino existente. Un rechazo no ejecuta el pago.
4. `observe(enemy: Enemy, id: String, run: DungeonRun) -> bool` comprueba que el historial real se extendió en exactamente una entrada y que corresponde al actor. Reutiliza la reconstrucción del pool sobre la instantánea del run. Descarta la referencia tras validarla. No emite la baja.
5. `status() -> Dictionary` devuelve una copia de la última lectura del pool. headline y guidance alimentan el HUD. La lectura describe progreso de combate hasta la última baja. El informe de cierre y la decisión de salida pertenecen a la arena y al run. Al salir, abandonar o revivir en refugio se descarta el lector. Revivir en el sitio conserva la visita.

La lista de objetivos no autoriza el acceso a ninguna variante. La única ruta consumidora conectada es el piloto de 106C.
