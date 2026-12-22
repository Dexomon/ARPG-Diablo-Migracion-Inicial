# GODOT-002E · Poderes, sets y Cubo de resonancias

Base exacta de #39: 7818be89b3db411dcccfb47e3ef5a78963009bed. APIs estáticas puras en res://loot/. El orden de dependencias es Loot/Gemas → poderes → sets → Cubo. El Cubo también usa el taller y el historial de Economía. resonance_catalog.gd contiene las definiciones de powers.mjs y sets.mjs en el orden original; random.gd comparte el hash FNV-1a de unidades UTF-16 y el flujo Mulberry32 con Loot.

## Identidad y resolución

| Módulo y firma | Resultado |
|---|---|
| powers_api.gd · unique_for(original: Dictionary) → Variant | Metadatos 2.0-007G1.1 o null. Incluye version, itemId, id, name, slot, cls, stat, condition, cost, roll y value. |
| verify_unique(original: Dictionary, metadata: Variant) → bool | Verifica original y metadatos completos regenerados, también la ausencia legítima de identidad. |
| resolve_powers(character: Dictionary, conditions: Dictionary = {}) → Dictionary | effects, modifiers, spent y budget. Prioridad arma, casco, pecho, guantes, botas, anillo, amuleto. |
| sets_api.gd · set_for(original: Dictionary) → Variant | Metadatos 2.0-007G2.1 con version, itemId, setId, name, slot, cls, o null. Sólo piezas elegibles de nivel 70, Maestro o superior y sin identidad única. |
| verify_set(original: Dictionary, metadata: Variant) → bool | Verificación completa desde la pieza generada. |
| resolve_gear_powers(character: Dictionary, conditions: Dictionary = {}) → Dictionary | powers, sets, modifiers, spent, budget, setSpent. Resuelve primero únicos, luego umbrales de 2/4/6 en orden de catálogo. |
| cube_api.gd · create_cube() → Dictionary | Estado 2.0-007G3.1 con extracted y consumed vacíos y assigned con tres familias a null. |
| verify_cube(input: Dictionary, shop: Variant = null, economy: Variant = null) → Dictionary | Copia del estado validado. Con taller comprueba que los consumidos sigan ausentes; con economía exige recibo para cada extracción. |
| cube_catalog(input: Dictionary) → Array | Las 21 definiciones con family, unlocked, roll 0,70 y value calculado sobre el máximo de catálogo. |
| cube_quote(input: Dictionary, command: Dictionary) → Dictionary | cost, gain y affordable. La ejecución verifica además recibo, saldo, semilla e identidad del resultado. |
| cube_transact(input: Dictionary, command: Dictionary) → Dictionary | shop, economy, cube, cost, gain, output (original nuevo o null). Confirmar los tres estados juntos. |
| resolve_cube_powers(character: Dictionary, cube: Dictionary, conditions: Dictionary = {}) → Dictionary | gear, effects del Cubo, modifiers finales, spent, budget y cubeSpent. |

Character requiere cls y level 1–70, y admite equipment (lista de envoltorios 007E). Las condiciones booleanas válidas son afterDodge, area, summon, alternating, guard, singleTarget y lowResource; las omitidas valen false. resolve_powers permite observar status class de un único; resolve_gear_powers comprueba además elegibilidad de la base y nivel requerido. El consumidor debe validar con la API de gemas las restricciones de gemas del conjunto equipado.

La prioridad final es únicos → umbrales de sets → Cubo en orden weapon, armor, jewelry. Se reserva presupuesto incluso para condition. class, pieces, level, duplicate y budget no añaden coste. Un poder vestido tiene prioridad sobre su réplica extraída, aunque su condición esté apagada. Los prefijos de los modificadores son poder/{itemId}, set/{setId}/{threshold} y cubo/{powerId}; cada entrada contiene id, category, source, stat y value. Consumir **sólo modifiers del resolvedor más completo usado**. Conservar aparte las fuentes ya calculadas por equipo, gemas y economía. El total disponible sigue siendo 100.

## Ejemplos de frontera

```gdscript
const Cube := preload("res://loot/cube_api.gd")
var cube := Cube.create_cube()
var result := Cube.resolve_cube_powers({"cls":"monje","level":70,"equipment":[]},cube,{"guard":true})
# result.modifiers == [], result.effects == [], result.spent == 0,
# result.cubeSpent == 0, result.budget == 100.
```

Request de taller: {shop, economy, cube, context, equipped, capacity}; los dos últimos opcionales ([] y 120). El contexto es un LootContext válido. Cada evidencia en extracted contiene original canónico 007D y receipt. consumed recoge los IDs completos de piezas eliminadas. assigned asocia cada familia con un ID de poder desbloqueado o null. Ejemplos independientes de comandos (sustituir PIEZA por el ID original correspondiente):

```json
[
 {"id":"x1","type":"extract","itemId":"PIEZA"},
 {"id":"a1","type":"ascend","itemId":"PIEZA","seed":4294967295},
 {"id":"t1","type":"transmute","itemId":"PIEZA","slot":"pecho","seed":0},
 {"id":"d1","type":"distill"},
 {"id":"s1","type":"assign","family":"weapon","powerId":"umbral"},
 {"id":"c1","type":"clear","family":"weapon"}
]
```

Con contexto habilitado, la consulta de distill y fondos suficientes devuelve `{"cost":{"gold":2000,"metal":12,"essence":4},"gain":{"shards":2},"affordable":true}`. El resultado de ejecutar incluye además output=null y los tres estados actualizados. Las recetas que consumen una pieza exigen desequiparla y retirar las gemas; eliminan su historial. Ascensión y transmutación conservan el límite JS de 8192 candidatos. Los recibos bloquean repeticiones sobre un mismo estado confirmado. El adaptador sigue siendo responsable de autenticar el contexto, serializar escrituras concurrentes y confirmar inventario/economía/Cubo atómicamente.

## Paridad y reproducción

Node 24.22.3, Godot 4.7.2 headless. 958 comparaciones con JS, cero fallos. 21 identidades únicas, 60 pares de set/ranura, todas las clases y 24 dificultades. Las muestras dirigidas usan los buscadores del laboratorio JS. Se comparan efectos, estados, orden, valores y presupuesto conjunto; se ejercitan condiciones verdaderas/falsas, falsificación, duplicados, procedencia Unicode y semillas uint32. 79 comandos de Cubo entre operaciones aceptadas y rechazadas. Se comprueba inmutabilidad de entradas y, para cada operación aceptada, restauración de cube con shop y economy reserializados a precisión completa. Regresiones: Balance 1406, Loot 1377, Gemas 605, Economía 583; arena 21/21 sin recursos opcionales y suite JS 163/163.

```sh
node godot-prototype/tests/loot/resonance_oracle.mjs > /tmp/resonance.jsonl
godot --headless --path godot-prototype --script tests/loot/resonance_parity.gd -- /tmp/resonance.jsonl
node --test --test-isolation=none tests/*/*.test.mjs
```

**Diferencias de representación.** El oráculo añade allocation a cada original JS según el contrato de #35. Los números discretos se comparan exactamente y las fracciones con tolerancia relativa 1e-12 en las pruebas. Para guardar diccionarios usar JSON.stringify(value,"",false,true). verify_unique admite también la representación JSON de los metadatos canónicos de Godot. Ante rechazo, resoluciones y comandos devuelven {}, cube_catalog devuelve [] y los predicados false. Las consultas de identidad devuelven null tanto para pieza sin identidad como para entrada inválida: validar el original si se necesita distinguir ambas situaciones. No se observaron discrepancias matemáticas en los casos ejecutados. No se ensayó persistencia en disco de partidas, integración gráfica ni rendimiento durante las búsquedas de recetas.
