# GODOT-004B + 005A: combate, personaje, Paragon, expedición
Base #40 535dd382, núcleo #39 7818be89. Se mantiene el proyecto web y el modo experimental previo. No merge.
## Uso
Montar según INSTALL_ORDER.md; importar project.godot en Godot y F5. El modo calibrado viene activado; --training conserva el campo de pruebas con Loot real, --demo conserva demo completo, --no-save desactiva checkpoint. Teclas I inventario, T taller, P Paragon, F6 guardar, F9 cargar último checkpoint válido (descarta cambios no guardados y reinicia expedición), F7/F8 próxima dificultad, R guarda y abre nueva expedición. El primer personaje recibe arma canónica de nivel 1 y las provisiones iniciales del taller; al cargar no se regalan otra vez.
## Fórmulas y fronteras
El combate evalúa fuentes canónicas del equipo (sin repetir mainStat incorporada en additive), críticos por muestra RNG, daño y defensa de Balance, ataque con duración 1/APS y snapshot al inicio. Guardia y esquiva activa mantienen comportamiento provisional. Vida máxima cambia sin curación gratuita. Las habilidades utilizan resourceGeneration, resourceCost y cooldown. El daño elemental está soportado por adaptador, los enemigos actuales realizan daño físico. El daño de habilidades usa coeficiente provisional (Barrido 36/28); gemas condicionales y healPerProc permanecen potenciales, sólo efectos permanentes incluidos. Perfiles de enemigos congelados al aparecer; el jefe de arena es minijefe; XP/ingresos/loot se conceden con el contexto anterior al premio, ID único de expedición, no segundo ledger de oro. Dificultades normal/difícil/experto/maestro; no tormentos desbloqueados. El balance natural de peleas queda por revisar.
Paragon usa presupuesto rank, cuatro ramas, reasignación gratis provisional. Validación de equipamiento se realiza antes de insertar gemas o equipar una pieza: se utiliza el API de gemas de Codex para prevenir más de tres legendarias o tipo legendario duplicado. La UI no concede ingresos ni XP.
## Guardado
Un personaje Guerrero. Dos checkpoints locales en user://edran-character con payload JSON + SHA256, generación creciente. Se valida sintaxis, checksum y compatibilidad de schemas; se reconstruye progreso con curva y recibos, inventario con regeneración y prueba de originales, wrappers y economía, presupuesto Paragon. Se publica el candidato entero o se rechaza. Archivos antiguos no se eliminan al encontrar una incompatibilidad en ambos; guardado bloqueado. No es protección anti-cheat. No persiste HP, posición, pociones, misión local, enemigos, pickups ni estado de combate; la expedición se reinicia. Límites 16 MiB, 100000 recibos XP y 100000 ranks de restauración; no escribe si excede. Copiar juego no migra archivos de usuario.
## Reproducción
```sh
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot-Test"
cd ../Edran-Godot-Test
godot --headless --editor --import --quit
godot --headless --fixed-fps 60 --script tests/calibrated_combat_smoke.gd -- --require-calibrated
godot --headless --script tests/character_profile_smoke.gd
godot --headless --script tests/paragon_allocation_smoke.gd
godot --headless --script tests/equipment_guard_smoke.gd
godot --headless --fixed-fps 60 --script tests/smoke.gd -- --demo
godot --headless --script tests/loot_integration_smoke.gd -- --training --require-loot
godot --headless --script tests/gem_bridge_smoke.gd -- --training --require-gems
godot --headless --script tests/workshop_smoke.gd -- --training --require-workshop
```
Godot 4.7.2 Linux headless, ensamblado con GLB/GLTF: calibrado 28/28, perfil 24/24, Paragon 15/15, guardia de equipo 9/9; regresiones arena 34/34, inventario 30/30, habilidades 24/24, misiones 14/14, progresión 35/35, rarezas 497/497, Loot 38/38, gemas 15/15, taller 40/40. Casos núcleo: Balance 1406, Loot 1377, gemas 605, economía 583; cero discrepancias. Se realizaron victorias con daño de prueba y golpe real por teclado, **no** una campaña natural ni aceptación visual/física Windows. Tests de perfil usan directorios aislados, nunca el guardado normal.

Node 24.22.3: las 163 pruebas JavaScript de todos los módulos también pasaron.
