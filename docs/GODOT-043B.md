# GODOT-043B — Contenido regional repetible
Base #117 e2b0802e05300143bca3ad979eda5eff2aa1ff19, referencia runtime #116.
12 plantillas originales, dos por familia, proyectadas sobre 35 regiones.
Se conservan sitios 028B, eventos 029B, regiones/campaña y todos los IDs.
## Auditoría de contratos
- ACTIVITY_API: ContractCatalog genera cinco ofertas por tablero, Board
  concilia bajas/claim; RiftRun tiene punto de entrada, reloj, progreso,
  guardián y resultado. Extrema exige 70/piedra/tier, no equiparar los
  desafíos regionales a fisuras, ni inventar payout. Estos módulos congelados.
- REGIONAL_EVENT_API: 25 EventSpec; reusar cinco familias/plantillas
  con idéntico conteo/plazo y fases, sin modificar EventState. REGIONAL_GAMEPLAY
  muestra relic, clear, defend y roaming como piloto real, rescate no activo.
- QUEST_CORE/CAMPAIGN_CONTENT/CAMPAIGN_ENCOUNTER: no contar visitas,
  NPC, jefes o élites de campaña por duplicado; regiones forest no tienen
  perfil élite regular, por eso se excluyen de ambas variantes élite.
- OPEN_WORLD_CONTENT: IDs sitio y tipo de catálogo (no gate, NPC, cofre,
  curación ni secreto visible por definición). Colocación no garantizada.
- REGION/ENCOUNTER_CONTENT: banda 1..14 por acto, perfiles existentes y
  roster consultado; no generar spawns; A valida enemigos disponibles.
## Variantes
| Familia | Variantes | Frontera |
|---|---|---|
| Cacería | Rastro de patrulla / Limpiar el puesto | roaming/clear existentes |
| Rescate | Auxilio en el refugio / Buscar a los rezagados | rescue existente pero no activo / propuesta |
| Defensa | Sostener el enclave / Cubrir la retirada | defend existente / propuesta |
| Investigación | Lectura del relicario / Marcas en los vestigios | relic existente / propuesta |
| Élites | Vigía de élite / Doble amenaza | arquetipo élite regular, dificultades 1/2; propuestas |
| Tiempo | Señales a contrarreloj / Brecha urgente | dificultad 1/2, plazos de fase; propuestas |
Resultan condiciones legibles y objetivo prioritario. No se cambian
misiones existentes ni canon. No se afirma rescate físico ni ejecución de
variantes nuevas. 044B filtra candidatos mediante disponibilidad A.
## QA realizada (Linux Godot 4.7.2 headless)
Copia temporal fuente sin perfil de usuario. Import editor exit 0; primer
intento de test detectó inferencia de tipo en capability, corregido a String.
Nueva suite 99638/99638, 560 proyecciones (35×4 semillas×4 dificultades),
6080 candidatos: referencias, prerequisitos, igualdad fases, IDs, límites,
copias, RNG local, determinismo, rechazo fuera de banda.
Regresiones exit 0: activity_smoke 27109/27109; quest_core_smoke 43244/43244;
events_smoke 12673/12673; region_smoke 130147/130147. Activity standalone sin
comprobaciones del core económico (no Balance/Loot ensamblado). No QA runtime.
```sh
godot --headless --editor --path godot-prototype --import --quit
godot --headless --path godot-prototype --script tests/regional_activity_content/catalog_smoke.gd
godot --headless --path godot-prototype --script tests/activities/activity_smoke.gd
godot --headless --path godot-prototype --script tests/quest_core/quest_core_smoke.gd
godot --headless --path godot-prototype --script tests/regional_event_core/events_smoke.gd
godot --headless --path godot-prototype --script tests/region_core/region_smoke.gd
```
Sin merge ni distribución.
