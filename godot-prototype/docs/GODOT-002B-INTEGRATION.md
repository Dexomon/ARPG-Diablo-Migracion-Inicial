# GODOT-002B-INTEGRATION · juego + núcleo de Loot

Base de gameplay PR #36 `e3857399ef323aa9970a378e9e1e810af34e5dc4`. Núcleo de verificación PR #35 `cd0330d55d4757230e53c990bb5510072c55538e` (incluye #31). Rama `feat/godot-002b-gameplay-integration`. No se copia ni modifica `balance/`, `loot/`, los módulos JS ni ramas de Codex. Se prueban juntos en carpeta temporal. Sin merge.

## Entrega
- `scripts/integration/loot_bridge.gd`: carga opcional de la API publicada, validación de entrada, seed/ordinal, copia y etiqueta para UI.
- `reward_issuer.gd`: sesión aleatoria, recibos idempotentes por identidad estable de spawn/cofre, contexto de nivel antes de XP, generación única.
- `equipment_stats.gd`: suma una vez bases de pieza/arma calibradas y afijos, evalúa Balance real con APS base del arma. No activa daño ni vida.
- `item_inspection.gd`: tooltip de nombre, rareza, clase/nivel, DPS base, estadísticas y engarces.
- Inventario: modo demo o loot2, no acepta objetos de otro esquema, equipamiento validado y swap atómico, copias defensivas. Si se solicita loot2 sin módulos obligatorios: unavailable, sin drops ficticios.
- Arena: el subconjunto de recompensas es de entrenamiento fija (nivel enemigo normal 1, jefe 2, cofre 1, dificultad 0). El generador cuenta con contexto auténtico de esa arena de prueba; XP y oro siguen provisionales. Una baja genera objeto sólo una vez. El cofre guarda su pieza pendiente cuando la mochila está llena.
- HUD/inspección: vista de atributos reales de Balance con equipo; salud y daño jugables siguen en la demo. Los resultados de equipar/desequipar se recalculan; los tooltips se actualizan al ascender.
- `tools/equipment-fixtures.mjs` y `tests/fixtures/equipment-reference.json`: 28 equipos completos de siete clases, niveles 1/20/70 con control normal y avanzado, paridad JS.
- `tools/assemble-project.mjs`: montaje de snapshots Git, código Godot, modelos originales, oráculos y configuración loot2 en carpeta nueva, sin fusionar ni sobrescribir. Manifiesto de commits y hashes.
- [Contrato de interfaces](../contracts/PARALLEL_API.md): todas las claves y tipos; API para Gemas 002C propuesta, pendiente de confirmar con Codex.

## Pruebas locales

Godot 4.7.2 headless, Node 24.22.3. Rama aislada con cápsulas: 21/21 arena, 30/30 inventario, 24/24 habilidades, 14/14 misiones, 31/31 progresión, 497/497 probabilidades, 4/4 modo sin núcleo. Copia temporal con #35: 38/38 integración, incluidas 1.344 comparaciones numéricas de raw/effective en 28 builds de siete ranuras, tolerancia 1e-12 por el mayor entre 1 y esperado. Casos de recepción duplicada, semilla fraccionaria, falsificación, equipar ranura incorrecta, nivel y clase, cofre y pickup con mochila llena, UI y actualización de XP. Montaje completo con modelos originales: importación headless sin errores, 34/34 arena, 30/30 inventario, 24/24 habilidades, 14/14 misiones, 36/36 progresión con Balance, 497/497 probabilidades, 1.406 comparaciones Balance y 1.377 objetos Loot sin discrepancias (incluye importación JS y JSON Godot). Node: 163/163. El ensamblador verificó hashes de todos los archivos y rechazó una salida existente. Las victorias se inducen por daño controlado, no constituyen pruebas de juego natural.

Comandos:
```sh
node godot-prototype/tools/equipment-fixtures.mjs
godot --headless --path godot-prototype --fixed-fps 60 --script tests/loot_integration_smoke.gd
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot"
godot --headless --path ../Edran-Godot --editor --import --quit
godot --headless --path ../Edran-Godot --fixed-fps 60 --script tests/loot_integration_smoke.gd -- --require-loot
godot --headless --path ../Edran-Godot --script tests/balance/parity.gd
godot --headless --path ../Edran-Godot --script tests/loot/parity.gd -- ../Edran-Godot/tests/loot/oracle.jsonl
```
Ejecutar regresiones demo desde el proyecto combinado añadiendo `-- --demo` a pruebas de escena; para progresión combinada `-- --demo --require-balance`. Los generadores JS originales que aparecen en las pruebas requieren el repositorio completo; los oráculos necesarios para Godot ya están incluidos por el ensamblador.

## Límites y próximos pasos
No hay persistencia ni economía real; los recibos bloquean repeticiones sobre la misma sesión, no transacciones concurrentes ni copias antiguas. La identidad de generación no autentica un evento, que debe provenir de gameplay. El sistema de cofre y las bajas son nodos de la arena. No se aplica todavía el resultado de Balance al daño/vida: decidir unidad numérica, mitigaciones, crítico, eventos de golpe y escudos antes. Sin medición física de FPS, aceptación visual ni comprobación en Windows. Gemas/002C se publicó durante la entrega (#37); ver la ampliación a continuación.

## Ampliación: núcleo #37 y puente de gemas
Se constató que #37 `6aea1b3b7cba9883e75a3086ad030ead64350f79` tiene la API contractual, con métodos heredados, división permanent/conditional y gem_healing. Se añadió `gem_bridge.gd` para evaluar envoltorios con aportes de gemas una sola vez, sin cambiar el inventario ni la escena. 605 casos (101 rechazos esperados) del oráculo #37, cero fallos; 15/15 pruebas del puente: paridad sin gemas, inserción pagada, condición legendaria, curación potencial separada, validación de nivel y copia defensiva. La dependencia ausente se rechaza sin inventar estadísticas. El ensamblador ahora fija #37 e incluye oráculos de gemas y Loot (145 archivos enumerados en manifiesto con modelos); la aceptación visual/Windows permanece pendiente. Consultar [CODEX_002D_NEXT.md](../contracts/CODEX_002D_NEXT.md) para el próximo encargo.
