# GODOT-002F — Poderes, sets y Cubo jugables
Base #42 58c498ef, núcleo 002E fe413008. No cambios en el núcleo ni JS. Ensamblador exporta también tools/balance-v2 al directorio temporal de generación del oráculo de resonancias.
C abre el panel de Cubo: lista 21 poderes, identidades de piezas, familias, gasto conjunto 100, activos/inactivos y requisitos de clase, condición y presupuesto. Seleccionar receta para cotizar, repetir el botón para confirmar. Maestro y nivel 70 requeridos para operaciones salvo limpiar asignación. Los consumos de objetos equipados o con gemas se rechazan; IDs consumidos no reingresan. Asignación por familia; se usa sólo el resolvedor final de Codex. Efectos permanentes modifican combate; guard por estado de Guardia (se recalcula al inicio y expiración), area por snapshot de habilidad Barrido. afterDodge, singleTarget, lowResource, alternating, summon y curación por proc aún no tienen autoridad temporal; no se activan en la escena. La vida máxima no regala HP. Guardados antiguos #42 se reconstruyen con cubo vacío; los nuevos verifican evidencia, recibos y ausencia de consumidos. No guardar ni cargar transacciones a medias. Recetas de búsqueda de hasta 8192 candidatos sin medición física de latencia.
## Pruebas
```sh
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Resonance-Test"
cd ../Edran-Resonance-Test
godot --headless --editor --import --quit
godot --headless --fixed-fps 60 --script tests/resonance_gameplay_smoke.gd -- --require-resonance
godot --headless --script tests/loot/resonance_parity.gd -- res://tests/loot/resonance_oracle.jsonl
```
Godot 4.7.2 Linux headless con modelos y cápsulas: 46/46 integración resonancias, 958/958 Codex 002E, 3971/3971 anteriores. Regresiones con modelos 28/28 combate, 24/24 perfil, 15/15 Paragon, 9/9 guardia de equipo, 34/34 arena, 30/30 inventario, 24/24 habilidades, 14/14 misiones, 35/35 progresión, 497/497 rarezas, 38/38 Loot, 15/15 GemBridge, 40/40 taller. Node 24.22.3 163/163. Los niveles y fondos endgame de los tests son fixtures, no recompensas UI. Aceptación gráfica/Windows y latencia de búsqueda de recetas pendientes.
## Paralelo
Chat B programa núcleo procedural GODOT-006A desde #42 en sus rutas exclusivas; Chat A mantiene gameplay/escena/instalador. Ver PARALLEL_API. No integrar rutas hasta validar commit exacto y pruebas.
