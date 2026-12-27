# GODOT-105C · Una visita, dos representaciones

Propiedad C. Desde la distribución ensamblada se carga `res://scripts/integration_c/c105_forest.gd`, sin autoload ni estado de personaje. El orquestador suministra el contexto confiable. Único id piloto `dungeon-variant/0/crypt`, seed uint32, nivel 1–70, dificultad 0–3.

- `preview(id: String, seed: int, level: int, difficulty: int) -> Dictionary` devuelve {variantId,layout,branches,objective,returnZone} o {}. El layout conserva edran-forest-recesses-1. El objetivo es informativo. No se crea una visita.
- `validate(input: Dictionary, id: String, seed: int, level: int, difficulty: int) -> bool` compara campos y tipos recursivamente con el documento reproducido desde contexto externo. No importa un guardado.
- `prepare(id: String, seed: int, level: int, difficulty: int, run_id: String, battle: CombatBridge) -> Dictionary` requiere un CombatBridge habilitado y el identificador de sesión del llamador. Devuelve {plan,run,profiles} o {}. Exclusivamente run recibe el layout V1 de DungeonBridge. profiles conserva las claves originales. El llamador no debe generar un segundo conjunto de enemigos.
- `c105_view.gd` hereda DungeonView. `configure_forest(plan: Dictionary, seed: int, level: int, difficulty: int) -> bool` valida y copia antes de añadir al árbol. Rechaza un segundo uso. El método configure heredado sólo admite V1.

El consumidor libera la vista ante rechazo, adjunta la aceptada como zona y usa plan.layout para minimapa, portal y posiciones. Debe descartar las referencias al salir. DungeonRun es la única autoridad de bajas y salida. No hay callbacks de pago, ni cambios de inventario o almacenamiento.
