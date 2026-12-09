# WORLD_V2 — 049B, candidato 1

API de catálogo **no activa**. Reutiliza los 35 IDs y display_name de WORLD_API v1; no toca get_zone, WorldTravel, RegionValidator, saves, balance ni #117. Los nombres de #150 y las conexiones propuestas del backlog se separan de la autoridad real. 5 hubs candidatos (hub/act-0..4), town e i0..3 conservados, 59 aristas recíprocas propuestas. Hubs y servicios son descripciones sin permiso de uso. Conexiones town–hub–campo y campos consecutivos propuestas; los viajes v1 permanecen intactos. Ajustes respecto al backlog para no isomorfismo: [].

## API estática (RefCounted, sin nodos/archivos)
- get_region(id), list_regions(): {id,name,actIndex,kind,biome,role,climate,civilization,layoutConcept,eventTheme,hubId,status,backlogId}; 35 fichas, copia profunda, {} desconocido. El prefijo legacy conserva kind técnico aunque cambie el ambiente narrativo.
- get_hub(id), list_hubs(): {id,actIndex,name,entryZone,services,status}; status proposal, no añadir a catálogo v1.
- neighbors(id): Array[String] ordenado; gate(from,to): {id,from,to,returnGateId,status}; identificador candidato gate-v2/<from>><to> (separador > inequívoco, no usar como recibo v1). {} si no existe.
- route(from,to,seed=0,act_only=-1): Array[String], BFS determinista sobre propuesta, seed uint32 rota desempate; act_only 0..4 restringe a región/hub de ese acto, -1 global. [] inválido. No prueba contacto, nivel, colisión ni desbloqueo. No modificar grafo al cambiar seed.
- legacy_gate_reference(from,to): {legacyGateId,candidateGateId,status,fallbackZoneId,requiresAuthority}. retained sólo si extremos existen en candidato; retired no inventa sustitución. {} si no es puerta v1.

## Migración: diseño, no ejecutor
1. A conserva backup/estado v1 original y esquema/recibos exactos. No reescribir IDs de zona, descubrimientos, waypoints, objetivos, bajas, seed ni recibos previos. No compartir saves entre perfiles.
2. Validar por separado versión, catálogo, grafo, requisitos y escena v2 antes de migrar. Regiones y discovery por ID estable, hubs nuevos no visitados; nunca autoactivar una piedra. Las referencias a puertas v1 conservan su identidad histórica, no reutilizar recibos en v2. Retired exige decisión de ruta nueva o retornar al mismo zoneId si el punto es seguro; si no hay posición validada A debe abortar o proponer retorno seguro al Refugio con confirmación. No sustituir ubicación a ciegas.
3. A revisa cada objetivo que depende de gate/vecino, reservas de élite, generadores, posiciones, viajes y guardados; sólo después de validación completa escribe nuevo snapshot versionado, de forma atómica con rollback. Ningún dato anterior se borra ni cambia desde B. No declarar CORE-001 aprobado.
4. #117 contiene mapas físicos candidatos town/f0/c0; no copiar ni generar de nuevo en 049B; 050B requerirá aprobación explícita y adaptar gate/retornos mediante contrato separado. No pasar v2 a RegionValidator v1.

## Pruebas
Node: node godot-prototype/tests/world_v2/catalog_oracle.mjs. Godot (pendiente): godot --headless --path godot-prototype --script tests/world_v2/world_catalog_smoke.gd. Oracle ejecutado en V8 sobre literal GDScript y fuente v1 exacta: 10986/10986; 100 seeds por acto, 3500 casos región/seed y retornos, no isomorfismo por permutación de los 7 nodos. Es prueba de datos y algoritmo JS de referencia, no ejecución del motor ni layout físico. CORE-013 y REG-*-01 quedan candidatos hasta QA motor y aprobación A.
