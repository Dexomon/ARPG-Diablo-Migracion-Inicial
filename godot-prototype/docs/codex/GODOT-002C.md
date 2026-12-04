# GODOT-002C · Gemas y taller

Rama feat/godot-002c-gems-workshop sobre cd0330d55d4757230e53c990bb5510072c55538e (#35). La auditoría de la base confirmó regeneración de origen, campo allocation reconstruible desde affixes, engarces naturales vacíos y verificación de la representación JSON a precisión completa. La API de #35 permanece como única autoridad para admitir una pieza recién generada. El taller conserva en original la pieza canónica y su procedencia durante todas las operaciones.

## API pública

Precargar `res://loot/gems_api.gd`. Todos los métodos son estáticos. Dependencias en orden: Balance de #31 y Loot de #35 → gem_rules (catálogos, dominios y fórmulas) → gem_sockets (envoltorio y costes) → gem_workshop (estado y transacciones) → gems_api (contribuciones). Los resultados son valores independientes de las entradas. El consumidor debe conservar el último estado aceptado.

| Firma | Resultado |
|---|---|
| rank_cost(rank_value: Variant) → int | XP para el siguiente rango legendario, 20 + 2 × rango entre 0 y 99. Devuelve −1 para rango inválido. |
| gem(input: Variant) → Dictionary | Copia normalizada con id, type, kind, rank, xp. kind es ordinary o legendary. XP omitida vale cero. ID hasta 512 unidades UTF-16. |
| gem_effect(input: Dictionary, slot: String, conditions: Dictionary = {}) → Dictionary | stat, value y active. Las condiciones booleanas admitidas son afterDodge, area, summon y alternating. Un efecto condicional inactivo tiene valor cero. |
| socketed_item(original: Dictionary) → Dictionary | Envuelve una pieza 007D.1 verificada en {version, original, added, sockets} de versión 2.0-007E.1. |
| verify_socketed(input: Variant) → Dictionary | Valida el original, cantidad de engarces, IDs, rangos y límite de una legendaria en pieza de encuentro nivel 70. Devuelve copia canónica. |
| socket_quote(input: Dictionary, method = "catalyst", catalyst = "universal") → Dictionary | Coste según engarces actuales e iLvl. catalyst admite universal o la familia weapon, armor o jewelry de la pieza. materials consume doble oro y polvo. |
| workshop(input: Dictionary) → Dictionary | Estado canónico {items, loose, wallet, receipts, rifts}. items contiene envoltorios, loose contiene gemas. wallet admite gold, dust, universal, weapon, armor y jewelry. Los saldos ausentes o nulos valen cero; el resto debe ser entero seguro no negativo. receipts y rifts son listas de IDs, vacías por defecto. |
| transact(input: Dictionary, cmd: Dictionary) → Dictionary | {state, cost}. Valida y copia todo el estado antes de operar y revalida antes de devolver. Un comando lleva type e id único. |
| contributions(equipment: Array, character_class: String, level: Variant, conditions: Dictionary = {}) → Dictionary | Comprueba ranuras, elegibilidad, identidades, nivel y límite de tres legendarias de distinto tipo. Devuelve effects, legendaryCount, healPerProc y contributions en orden de equipo/engarce. permanent y conditional dividen esa última lista por procedencia. Enviar al evaluador una sola vez la lista contributions. |
| gem_healing(max_health: float, heal_per_proc: float, procs_per_second: float, coefficient: float = 1) → float | Vida potencial por segundo, hasta 3 % de la vida máxima. Devuelve NaN para magnitudes inválidas. |

Los métodos de diccionario devuelven {} ante rechazo. Cada contribución incluye id, category, source, stat y value. Los porcentajes se expresan en fracciones. La amatista aporta sólo a healPerProc. Evaluar la misma carga con otro escenario recompone las fuentes condicionales. El adaptador de gameplay seguirá siendo responsable de combinar las fuentes del equipo con las de gemas y aplicar estadísticas.

| type de comando | Campos además de id | Efecto |
|---|---|---|
| add | itemId, method y catalyst opcionales | Añade un engarce vacío y paga el coste cotizado. |
| insert | itemId, index, gemId | Mueve una gema suelta al engarce vacío. |
| remove | itemId, index | Devuelve a loose la gema de ese engarce. |
| combine | gemIds con tres IDs distintos | Consume tres ordinarias del mismo tipo y rango y oro equivalente a 100 × rango. Crea combine/id al rango siguiente. |
| riftXp | gemId, riftId, tier 1–100, inTime booleano | Entrega XP una vez por fisura, a gema suelta o engarzada. Admite varios ascensos y deja XP cero al alcanzar 100. |

## Paridad, persistencia y límites

El oráculo ejecuta gems.mjs, loot.mjs y la evaluación calibrada real de JavaScript. Sólo al serializar el fixture agrega al original el mapa allocation exigido por #35. Para persistencia del estado usar JSON.stringify(state, "", false, true); al cargar, usar workshop sobre el diccionario parseado. Los enteros JSON se comprueban antes de convertir. El validador de #35 acepta su representación de transporte canónica. JavaScript congela las salidas y lanza RangeError; Godot devuelve copias y las señales de rechazo descritas arriba. La función de curación recibe explícitamente vida máxima y fracción por activación. Se expone la lista de fuentes en vez de recalcular el personaje completo dentro del taller.

Los recibos protegen la secuencia sobre el último estado. Un snapshot antiguo puede reproducir una operación anterior. Para autoridad persistente, el integrador debe confirmar conjuntamente inventario, saldos, recibos y revisión del estado. Una envoltura válida por estructura tampoco prueba por sí sola que se haya pagado un engarce. Este lote no escribe guardados.

## Pruebas ejecutadas

Godot 4.7.2 Linux headless y Node 24.22.3. 605 casos contra JS, 101 rechazos esperados y cero fallos. 240 efectos (180 ordinarios y 60 legendarios), 7 creaciones de envoltura, 110 cotizaciones, 35 transacciones, 7 validaciones de taller, 5 de envoltorio, 197 evaluaciones de aportes y 4 de curación. Se compara cada entrada antes y después, y se restaura cada transacción aceptada desde JSON. Los aportes válidos se pasan al evaluador de #31. Los conteos y los enteros se comparan exactamente, los números fraccionarios con tolerancia relativa 1e-13.

Regresiones: 1.406 casos de Balance, 1.377 piezas Loot (incluidas las importaciones JS y las relecturas JSON), arena 21/21 sin activos opcionales y suite JS 163/163. No hubo diferencias matemáticas observadas en los casos ejecutados.

```sh
node godot-prototype/tests/loot/gems_oracle.mjs > /tmp/gems.jsonl
godot --headless --path godot-prototype --script tests/loot/gems_parity.gd -- /tmp/gems.jsonl
node godot-prototype/tests/loot/oracle.mjs > /tmp/loot.jsonl
godot --headless --path godot-prototype --script tests/loot/parity.gd -- /tmp/loot.jsonl
godot --headless --path godot-prototype --script tests/balance/parity.gd
godot --headless --editor --path godot-prototype --import --quit
godot --headless --fixed-fps 60 --path godot-prototype --script tests/smoke.gd
node --test --test-isolation=none tests/*/*.test.mjs
```

## Encargo preparado para GODOT-002D

Partir de la revisión aceptada de este taller. Usar economy.mjs y economy.test.mjs como oráculo de 007F. Portar por separado stock de metal, essence y shards, historial por ID de pieza, materialización de estrellas, encantamiento y reforja, recibos y reclamos. Conservar la pieza 007D y su envoltorio 007E y reconstruir el resultado desde el historial. Probar repetición de comandos, saldo insuficiente, historial huérfano, afijos incompatibles, conservación de gemas y relectura JSON. Coordinar con el adaptador de inventario la confirmación atómica antes de conectar economía a escenas.
