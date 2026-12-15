# GODOT-115A — Progreso regional y base de campaña V2

Base exacta: 114A.1, cba74b1d43f1f62d49d2100904d3b4c561eebc7f.
Destino de distribución: play/godot (única versión oficial), tras gate acumulativo.

## Implementación activa
- Journey.visit_snapshot() proyecta los contextos congelados, seed, dificultad, revisión, accesos y visitas regionales de la expedición actual. Reemplaza la entrada de la región actual con el estado vivo, no suma dos veces una visita. En mazmorras y fisuras toma el registro de retorno existente, no la población de la instancia.
- Journey.world_progress() cuenta regiones y refugios visitados y bajas regionales. No afirma haber limpiado una región ni contabiliza las bajas internas de mazmorras como bajas regionales.
- Menú Esc de Expediciones muestra las cifras anteriores. El historial comienza de nuevo al iniciar otra expedición, coherente con el guardado actual.
- Se amplían pruebas de viaje y mazmorra para comprobar transición real, copias defensivas, no duplicación y retorno de una instancia.

## Incorporación B093 (#316)
Cinco rutas de la entrega 4518634bb9379b46ae6c4c190d68cd4050703c56, cuatro conservadas exactamente. En objective_routes.gd se elimina exclusivamente el preload Chains no utilizado, cuya dependencia event_chains no está todavía integrada. Se conservan los predicados, contratos y oráculo B; la API Rules ya presente en A satisface las llamadas usadas. El smoke de B se añade al gate.
El proyector de rutas de 28 encargos de actos II–V sigue explícitamente runtimeEnabled=false: requiere autoridad de campaña y enlace de NPC reales. No se afirma que la campaña esté activa.

## Límites
visit_snapshot es un DTO en memoria (Vector3 de supervivientes incluido); todavía no constituye un formato serializable/restaurable de mundo. No se modifica el checkpoint V2 ni los guardados legacy; persistencia completa requiere validación canónica, estado de contratos/eventos/instancias, identidad de sesión y liquidación atómica de recibos. No afirmar QA visual/FPS ni resultados de motor antes del gate. El usuario no necesita otra carpeta o rama jugable.
