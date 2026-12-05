# GODOT-007B · QA del Atlas de disciplinas

Base #56, 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5. [API de auditoría](../contracts/PASSIVE_QA_API.md). El núcleo, el perfil y el catálogo del piloto permanecen en su revisión original.

## Paridad y restauración

Semilla 0x7b2026. Node usa el PAS-01 del mismo commit. 2100 secuencias independientes de 12 operaciones, 300 por clase; se alternan perfiles vacíos y perfiles preparados con compras reales hasta maestría y engarce. Los estímulos mezclan acciones válidas, ID inexistente o duplicado, objetos de tipos incorrectos, revisión fraccionaria, autoridad de otro personaje, elección/joya inválida y recibos insuficientes, repetidos o fuera del dominio. Godot encadena su propio resultado tras aceptación, conserva el estado tras rechazo y coteja la respuesta completa, la autoridad y el estado anterior tras cada llamada. Comparación estructural exacta, sin tolerancia; el mismo entero leído como float JSON conserva su valor.

| Operación | Aceptadas | Rechazadas |
|---|---:|---:|
| allocate | 236 | 2774 |
| refund | 151 | 2899 |
| reset | 1542 | 558 |
| sync_points | 1113 | 1873 |
| plan | 732 | 2212 |
| mastery | 643 | 2328 |
| socket | 715 | 2355 |
| serialize | 1371 | 729 |
| deserialize | 284 | 2685 |

25.200 comparaciones, cero diferencias en esa matriz. En una suite independiente de **ocho sondas** hubo cuatro diferencias de frontera reproducibles. Revisión equivocada, clase ajena y recibo válido sin respaldo se rechazaron en ambos motores. Ambos lectores aceptaron una clave JSON duplicada y utilizaron la última.

| Caso mínimo (autoridad válida y estado vacío) | JS | Godot #56 | Propuesta separada para A |
|---|---|---|---|
| empty con jewels:null | Acepta como lista vacía | Rechaza | El adaptador puede emitir []; si se requiere paridad de importación, normalizar null como [] en el núcleo. |
| deserialize(raw,a,null) | Rechaza la revisión explícita | Acepta como omisión | Al verificar concurrencia pasar siempre un entero; si se necesita distinguir omisión y null, acordar una sobrecarga o centinela. |
| mastery(s,42,null,a) sin elección previa | Acepta y aumenta revisión | Rechaza el tipo del ID | Mantener validación de String en el adaptador; acordar con A si corresponde endurecer el oráculo. |
| Texto JSON de perfil válido con coma final | Rechaza sintaxis | Acepta y normaliza | Para interoperabilidad importar JSON estricto antes de deserialize o limitar el intercambio al serializador canónico. |

Las sondas registran explícitamente el comportamiento distinto. Su código de salida comprueba que se reproduce esta línea base; no cuenta esas cuatro diferencias como equivalencias. Los cambios propuestos requieren decisión y revisión independientes. Las dos suites usan entradas finitas y acotadas; se ejercitaron estados de prueba en memoria.

## Rendimiento sintético

Cada tamaño incluye las siete raíces. Los demás nodos tienen enlaces a distancias 1, 7 y 17; hay ciclos, caminos alternativos y claves con coste 2. Se verifica la ruta completa de Godot contra Dijkstra JS para siete raíces con destinos a media distancia del índice cíclico. Se prueba también una compra vecina y su reembolso. Estos cuatro grafos son fixtures exclusivos de QA, distintos del piloto y del generador del visor PAS-02.

Godot 4.7.2.stable Linux headless, Node 24.22.3, AMD EPYC 9V74, 3 CPU visibles, cuota cgroup de 2 CPU y 8 GiB. Una pasada de calentamiento y 21 muestras por operación y tamaño en el mismo proceso, rotando siete clases. Valores mediana / p95 por rango más próximo. Medición con Time.get_ticks_usec alrededor de cada llamada. Memoria en bytes por diferencia de OS.get_static_memory_usage antes/después de crear la instancia, con la definición ya cargada.

| Nodos / aristas | Crear (ms) | Cotizar (ms) | Asignar vecino (µs) | Reembolsar (µs) | Memoria retenida (bytes, mediana / p95) |
|---|---:|---:|---:|---:|---:|
| 120 / 321 | 3,680 / 4,109 | 1,360 / 2,260 | 53 / 73 | 43 / 66 | 179412 / 179412 |
| 500 / 1461 | 17,292 / 21,350 | 18,415 / 25,320 | 89 / 144 | 49 / 72 | 747892 / 747892 |
| 1687 / 5022 | 68,759 / 79,200 | 73,620 / 99,005 | 109 / 179 | 53 / 58 | 2536352 / 2536352 |
| 2400 / 7161 | 95,807 / 113,103 | 108,539 / 133,485 | 115 / 172 | 53 / 61 | 3651060 / 3651060 |

Cero fallos funcionales en el ensayo de escala. Estas cifras excluyen construcción del fixture y dibujo; la memoria cubre asignaciones estáticas registradas por Godot, sin RSS ni pico de Dijkstra. No son FPS ni un umbral de aprobación. Para A: reutilizar la instancia del catálogo y cotizar cuando cambie el destino. Guardar la última ruta por catálogo/hash, personaje, revisión y objetivo; invalidar cuando cambie la autoridad de recibos. Tras asignar o reembolsar, actualizar la presentación afectada y volver a cotizar antes de confirmar otra compra. No extrapolar estos tiempos a una GPU o dispositivo físico.

## Auditoría de efectos

Los 120 nodos asignables tienen id, region, cost, kind, label, discipline, options y requirements; las siete raíces añaden root. kind/discipline clasifican la intención, options/requirements gobiernan elecciones y cost está en puntos del Atlas. Ninguno especifica identificador de estadística, operador, magnitud, unidad de combate, evento ni orden de aplicación. equipment_stats agrega fuentes identificadas y character.mjs suma valores en unidades finales y aplica límites. Traducir un nombre como Guardia alta a armadura, reducción o bloqueo sería una decisión nueva. Tampoco hay composición demostrada de pérdidas o conversiones de claves. Resultado: 120 asignables y 7 raíces unmapped, 0 supported, sources vacío. Rechazadas 635 mutaciones individuales y cuatro instantáneas incompletas; verificados JSON y copias independientes.

**Decisiones numéricas pendientes de Dexo, sin implementación.** Para cada intención candidata definir primero estadística y unidad (puntos de armadura, fracción de reducción o probabilidad), operación y límites. Para maestrías, especificar si reemplazan o agregan; para claves condicionales, fijar disparador, duración, coste y contrapartida. Sólo después contrastar magnitudes en el laboratorio de Balance y asignar IDs de fuente estables.

## Reproducción desde la raíz

```sh
qa=godot-prototype/tests/passive_qa
node "$qa/oracle.mjs" sequences > /tmp/atlas-sequences.jsonl
timeout 300 godot --headless --path godot-prototype --script tests/passive_qa/sequences.gd -- /tmp/atlas-sequences.jsonl
node "$qa/boundaries.mjs" > /tmp/atlas-boundaries.jsonl
godot --headless --path godot-prototype --script tests/passive_qa/boundaries.gd -- /tmp/atlas-boundaries.jsonl
node "$qa/oracle.mjs" graphs > /tmp/atlas-graphs.jsonl
timeout 300 godot --headless --path godot-prototype --script tests/passive_qa/scale.gd -- /tmp/atlas-graphs.jsonl
godot --headless --path godot-prototype --script tests/passive_qa/audit.gd
node godot-prototype/tests/passives/oracle.mjs > /tmp/atlas-007a.jsonl
godot --headless --path godot-prototype --script tests/passives/parity.gd -- /tmp/atlas-007a.jsonl
node --test --test-isolation=none tests/passives-v2/*.test.mjs
```

Regresión ejecutada: 940/940 comparaciones 007A y 15/15 pruebas Node del Atlas. El core de combate, la UI y los guardados reales quedan fuera de estas pruebas.
