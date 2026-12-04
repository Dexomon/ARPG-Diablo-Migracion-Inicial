# Taller de entrenamiento de Edran
Base gameplay #38 fafe9d3, núcleo #39 7818be89. Ver INSTALL_ORDER.md. No merge.
## Uso
- E: recoger y abrir cofre; I: inventario; T: taller. No se abren ambos paneles a la vez. Mientras se usa el panel el jugador no ataca ni se mueve, pero los enemigos siguen activos. R reinicia.
- Seleccionar pieza. Los huecos y afijos se indexan desde 0. Para combinar, seleccionar 3 gemas iguales del mismo rango. Para reciclar, desequipar y extraer gemas antes.
- Fabricar elige una ranura y consume recursos del taller. La pieza creada es canónica y aparece en la mochila. Las estrellas y los afijos modificados no reemplazan el original. Las estadísticas del personaje se recalculan para vista previa.
- Fondos de laboratorio virtuales desde inicio; saldo de arena, XP y daño de entrenamiento permanecen separados. Sin XP de fisuras, ingresos canónicos ni guardado. No se modifica la curva ni la mecánica de Codex.

## Pruebas reproducibles
Desde el repositorio (Node 24.22.3, Godot 4.7.2 Linux headless):
```sh
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot-Test"
cd ../Edran-Godot-Test
godot --headless --editor --import --quit
godot --headless --script tests/workshop_smoke.gd -- --require-workshop
godot --headless --script tests/loot_integration_smoke.gd -- --require-loot
godot --headless --script tests/gem_bridge_smoke.gd -- --require-gems
godot --headless --script tests/loot/economy_parity.gd -- res://tests/loot/economy_oracle.jsonl
godot --headless --script tests/loot/gems_parity.gd -- res://tests/loot/gems_oracle.jsonl
godot --headless --script tests/loot/parity.gd -- res://tests/loot/oracle.jsonl
godot --headless --script tests/balance/parity.gd -- res://tests/balance/oracle.jsonl
godot --headless --fixed-fps 60 --script tests/smoke.gd -- --demo
```
Resultados: 40/40 taller (cápsulas y modelos), 38/38 Loot, 15/15 GemBridge, 583 economía, 605 gemas, 1377 objetos, 1406 operaciones Balance sin fallos. Demo 34/34 arena con modelos, 30/30 inventario, 24/24 habilidades, 14/14 quests, 35/35 progresión, 497/497 rarezas. `node --test tests/balance-v2/*.test.mjs`: 98/98. Importación sin errores. Verificación visual, GPU, Windows físico y combate natural pendientes.
