# GODOT-002D · Economía 007F.1

Base de #37: 6aea1b3b7cba9883e75a3086ad030ead64350f79. Contratos PARALLEL_API y CODEX_002D_NEXT consultados en fafe9d3 de feat/godot-002b-gameplay-integration. El punto de entrada para el adaptador es `res://loot/economy_api.gd`. Incluye los métodos estáticos de economy_history.gd por herencia. Se reutilizan Loot, Gemas y las curvas de #31. random.gd admite la semilla uint32 directa para reforja y conserva la inicialización con hash para el botín generado.

## API pública

| Firma | Uso y salida |
|---|---|
| create_economy(stock: Dictionary = {}) → Dictionary | Devuelve Economy vacía de historial, recibos y cobros. Los tres materiales ausentes o nulos se inicializan a cero. |
| materialize(item: Dictionary, history: Array = []) → Dictionary | Verifica el envoltorio de gemas y reproduce operaciones en orden. Devuelve stars: int, locked: int o null, rolls: Array de stat, roll, maxPoints y points, y piece: Dictionary de equipo calculado (slot, ilvl, rarity, id, budget, spent, affixes, weapon). |
| history_for(economy: Dictionary, item_id: String) → Array | Copia de operaciones o [] si no hay historial. Usar sobre economía verificada. |
| verify_economy(input: Dictionary, shop: Dictionary) → Dictionary | Valida taller, materiales, recibos y cobros separados sin repeticiones, existencia de cada pieza y posibilidad de reproducir su historial. Devuelve economía normalizada. |
| forget(economy: Dictionary, item_id: String) → Dictionary | Copia sin el historial de una pieza. Requiere una economía previamente verificada con el taller; conserva los recibos. |
| salvage_quote(item: Dictionary) → Dictionary | Cantidades de gold, metal, essence y shards de la pieza original. |
| income_quote(context: Dictionary) → Dictionary | Cantidades de gold, metal, essence, shards y dust según actividad, nivel de encuentro y dificultad del contexto Loot. |
| economy_quote(economy: Dictionary, shop: Dictionary, command: Dictionary, context: Dictionary = {}) → Dictionary | {cost} o {gain}. Es un precio: la elegibilidad final, el saldo y los recibos se comprueban al ejecutar. |
| economy_transact(request: Dictionary, command: Dictionary) → Dictionary | Éxito: {shop, economy, cost} o {shop, economy, gain}, sobre copias. Fallo: {}. Confirmar ambos estados juntos. |
| contribution_patch(item: Dictionary, history: Array = []) → Dictionary | {originalId: String, replaceAffixIds: Array[String], affixes: Array[Dictionary], starContributions: Array[Dictionary]}. Cada afijo lleva id, category, source, stat, value, points. Cada estrella lleva esos mismos campos salvo points. |

Los argumentos item son envoltorios 007E con original 007D validado por #35, incluido allocation. La pieza materializada pertenece al esquema matemático 007C. Los IDs de pieza completos se comparan literalmente. El adaptador filtra replaceAffixIds de sus fuentes, inserta affixes, incorpora starContributions y mantiene las fuentes de base y de gemas una vez. La curación potencial sigue separada. Para una misma revisión se recompone el total desde el equipo, sin aplicar el parche repetidamente sobre un acumulador.

## Estructuras y ejemplos

Economy contiene version: String, stock: Dictionary, history: Array de {itemId: String, ops: Array}, receipts y claims como listas de String. Stock sólo admite metal, essence y shards. Todos los saldos y contadores son enteros seguros no negativos. El taller de #37 conserva oro, polvo y catalizadores. Request contiene shop, economy, context para fabricar o cobrar, equipped (IDs, por defecto []) y capacity (1–10000, por defecto 120).

Ejemplo de solicitud inicial de ingreso:

```json
{"shop":{"items":[],"loose":[],"wallet":{"gold":0}},"economy":{"version":"2.0-007F.1","stock":{"metal":0,"essence":0,"shards":0},"history":[],"receipts":[],"claims":[]},"context":{"encounterId":"campo","rewardId":"j1","cls":"guerrero","source":"jefe","encounterLevel":1,"playerLevel":1,"difficultyIndex":0}}
```

Comandos independientes. Para los ejemplos con itemId, sustituir PIEZA por el identificador canónico de una pieza propia:

```json
[
  {"id":"t1","type":"income","claimId":"campo/j1"},
  {"id":"t2","type":"fabricate","slot":"arma","seed":12345},
  {"id":"t3","type":"star","itemId":"PIEZA"},
  {"id":"t4","type":"enchant","itemId":"PIEZA","index":0,"stat":"vit"},
  {"id":"t5","type":"reforge","itemId":"PIEZA","seed":4294967295},
  {"id":"t6","type":"salvage","itemId":"PIEZA"}
]
```

Hasta 100 operaciones por pieza, cinco estrellas y un único índice encantable; la reforja conserva el afijo bloqueado. La fabricación examina hasta 512 candidatos y usa el primer objeto de ranura y clase compatibles. Desmantelar requiere pieza desequipada y sin gemas, retira su historial y no devuelve el coste de sus mejoras. Las modificaciones se reconstruyen desde la procedencia original.

## Verificación

Node 24.22.3, Godot 4.7.2 headless. 583 filas contra el JS original, incluidos 377 comandos y 32 rechazos esperados. Se revisó la inmutabilidad de las entradas y se restauró cada transacción aceptada desde JSON a precisión completa. Se compararon 168 contextos de ingreso y 168 ciclos fabricar/desmantelar (siete clases × 24 dificultades): siempre disminuyó el oro y ningún material aumentó. Para arma ancestral, pecho primordial y amuleto ordinario se compararon raw y effective con evaluateEconomicCharacter tras cinco estrellas, encantamiento y reforja con gema equipada. Se probaron IDs Unicode largos, bloqueo de índice, capacidad, materiales insuficientes, desbordamiento, historial huérfano, semillas fraccionarias, doble cobro y reutilización de recibos. Discretos exactos, fracciones con tolerancia relativa 1e-12.

Regresiones: Balance 1406 comparaciones; Loot 1377 piezas; Gemas 605 casos; arena 21/21 sin activos opcionales; JavaScript 163/163. Cero fallos observados.

```sh
node godot-prototype/tests/loot/economy_oracle.mjs > /tmp/economy.jsonl
godot --headless --path godot-prototype --script tests/loot/economy_parity.gd -- /tmp/economy.jsonl
node godot-prototype/tests/loot/gems_oracle.mjs > /tmp/gems.jsonl
godot --headless --path godot-prototype --script tests/loot/gems_parity.gd -- /tmp/gems.jsonl
node godot-prototype/tests/loot/oracle.mjs > /tmp/loot.jsonl
godot --headless --path godot-prototype --script tests/loot/parity.gd -- /tmp/loot.jsonl
godot --headless --path godot-prototype --script tests/balance/parity.gd
godot --headless --editor --path godot-prototype --import --quit
godot --headless --path godot-prototype --fixed-fps 60 --script tests/smoke.gd
node --test --test-isolation=none tests/*/*.test.mjs
```

**Diferencias de frontera.** Godot devuelve {} ante rechazo donde JS lanza excepciones. Los historiales admiten sólo los campos publicados por tipo de operación. Los enteros de JSON se validan antes de convertirlos. La restauración usa JSON.stringify(result, "", false, true). La identidad de fabricación incluye el prefijo craft/ en el rewardId y el conjunto debe caber en el límite de 128 unidades UTF-16 del contexto. Los recibos protegen el último estado confirmado; el consumidor debe autorizar la actividad y coordinar concurrencia y persistencia. Los ensayos ejercitan el núcleo headless, sin medir la economía de una campaña jugada.

## Siguiente encargo · GODOT-002E

Partir de la revisión aceptada de economía. Portar powers.mjs, sets.mjs y cube.mjs en etapas contrastadas con sus pruebas. Conservar la identidad original para determinar elegibilidad, reconstruir mejoras mediante materialize y aplicar una sola vez las fuentes de afijos, gemas y estrellas. Acordar con ChatGPT los IDs de contribución, el orden y el presupuesto compartido antes de integrar al adaptador. Validar prioridades, condiciones, umbrales de set, selección de Cubo, deduplicación, relectura JSON y compatibilidad entre clases. La implementación de esos sistemas queda para el siguiente lote.
