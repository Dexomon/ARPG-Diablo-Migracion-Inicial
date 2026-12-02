# ARPG-007E — Engarces, gemas y taller candidato

Base main `abaa8812be7b76032413b0b3d1a0470196b085ab`, PR #9 integrado. Rama `feat/arpg-007e-gems-workshop`. Implementación aislada sobre los módulos de 007D y 007C2; no se modifica el motor, HTML, CSS, legacy, guardados ni las reglas previas. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 abierta.

## Contrato del taller

`socketedItem(original)` conserva la pieza 007D original validada por `verifyLoot`, incluso sus engarces naturales vacíos, afijos, calidad, iLvl y procedencia. El envoltorio versionado 2.0-007E.1 contiene original, added y sockets efectivos. `verifySocketed` comprueba cantidad, límite, rango y tipo de gemas, IDs únicos y elegibilidad; devuelve una copia canónica congelada. El máximo es tres para arma, casco, pecho, anillo y amuleto, cero para guantes y botas. Son hasta 15 engarces en el equipamiento de siete ranuras del laboratorio. Ningún engarce reemplaza un afijo. No hay modificación de la generación natural ni de sus probabilidades.

`workshop` valida inventario de piezas, gemas sueltas, billetera de enteros seguros no negativos, IDs de piezas y gemas sin duplicados (incluso entre sueltas y engarzadas), recibos y fisuras reclamadas. `transact(state, command)` opera sobre copia validada; devuelve estado congelado y coste sin modificar la entrada. Operaciones: add, insert, remove, combine, riftXp. Repetir ID de transacción en el estado actualizado es rechazado. Fallos no cobran ni destruyen recursos. Insertar mueve una gema suelta a un engarce vacío; retirar la devuelve gratuitamente, sin destruir la pieza ni la gema. Gemas ordinarias del mismo tipo pueden repetirse, cada una con identidad propia.

`socketQuote` calcula sobre la cantidad n de engarces efectivos y el iLvl original i:

- Catalizador específico de arma/armadura/joyería o universal: oro = round(2000 × (1 + 0,05 × max(0,i−70)) × 2^n). Consume uno si n=0/1, dos si n=2.
- Alternativa de materiales: doble oro y 5 × 2^n de polvo. Sin catalizador.
- Al alcanzar máximo, la operación no está disponible.

| Engarce añadido a iLvl 100 | Oro con catalizador | Catalizadores | Oro sin catalizador | Polvo |
|---|---:|---:|---:|---:|
| 1.º | 5000 | 1 | 10000 | 5 |
| 2.º | 10000 | 1 | 20000 | 10 |
| 3.º | 20000 | 2 | 40000 | 20 |

Costes candidatos, no calibrados por tiempo de obtención. Un objeto con engarce natural comienza directamente en el coste correspondiente. Los saldos representan recursos del laboratorio; no hay todavía drops de catalizadores, artesanos gráficos ni economía persistente. El envoltorio valida la estructura y preserva el origen, pero no demuestra el pago histórico: un cliente que edite el estado podría fabricar una copia válida. Los recibos bloquean repeticiones sobre el mismo estado actualizado, no sobre copias antiguas ni estados concurrentes. Integrar una autoridad y persistencia atómica en ARPG-008/003 y economía posterior.

## Gemas ordinarias

Seis tipos, rangos enteros 1–10. Efecto = valor máximo de la tabla × rango/10; porcentajes expresados como fracciones en el código. Pueden repetirse. La combinación consume tres gemas sueltas del mismo tipo/rango y 100 × rango de oro, devuelve una gema de rango siguiente e ID derivado de la transacción; no admite combinar rango 10. La cadena desde rango 1 exigiría 19683 gemas para una de rango 10 si no hubiera drops de rangos superiores: se mantiene pendiente calibrar la adquisición y ofrecer rangos avanzados en endgame.

| Gema | Arma, rango 10 | Casco/pecho, rango 10 | Anillo/amuleto, rango 10 |
|---|---|---|---|
| Rubí | +4,5% daño aditivo | +2,5% daño aditivo de habilidades | +3% daño aditivo |
| Zafiro | +4% generación de recurso | +3% vida | +3% generación de recurso |
| Esmeralda | +5 puntos porcentuales daño crítico adicional | +0,6 pp probabilidad crítica | +1 pp probabilidad crítica |
| Topacio | +2,5 pp reducción de coste | +1,5 pp reducción de enfriamiento | +2 pp reducción de enfriamiento |
| Amatista | 0,15% vida por activación | 0,10% vida por activación | 0,12% vida por activación |
| Diamante | +0,6 pp reducción general | +0,8 pp reducción general | +0,6 pp bloqueo |

El presupuesto se reserva por engarce, separado del presupuesto de afijos. No se multiplica por rareza, calidad, Tormento ni iLvl. Quince rubíes de rango 10 suman 0,315 de daño general y 0,15 de habilidad: 0,465 aditivo aplicable a las habilidades sintéticas, no +46,5% de DPS garantizado. Quince gemas defensivas no duplican el escalado de vida. `evaluateGemCharacter` verifica las piezas y gemas equipadas, construye contribuciones identificables (categoría gema) y reutiliza `evaluateLootCharacter` / `evaluateCalibrated`. Sin gemas, reproduce 007D exactamente dentro de tolerancia. Los límites de críticos, defensa y recursos se aplican por el evaluador anterior. `gemHealing` modela curación potencial por segundo = vida máxima × min(0,03, suma de fracciones por activación × activaciones/s × coeficiente), coeficiente [0,1]. No aplica curación ni eventos reales.

## Gemas legendarias

Rango entero 0–100, una por pieza, hasta tres activas por personaje, no repetir tipo activo (decisión candidata adicional). Requieren personaje 70 para evaluar y pieza originada en encuentro de nivel 70 para insertar; no se exige rareza específica. Efecto = base + extra × rango/(rango+30), siempre dentro de la categoría aditiva correspondiente, sólo cuando la condición declarada es verdadera.

| Identificador y nombre de diseño | Estadística | Base | Extra asintótico | Condición |
|---|---|---:|---:|---|
| coloso — Corazón del Coloso | Vida porcentual | 5% | 10% | Siempre |
| depredador — Eco del Depredador | Daño aditivo | 4% | 12% | Después de esquiva |
| abismo — Lágrima del Abismo | Daño de habilidad | 4% | 12% | Área |
| invocador — Sello del Invocador | Daño de habilidad | 4% | 12% | Invocación |
| corona — Corona de Cenizas | Daño de habilidad | 4% | 12% | Alternancia elemental |
| pulso — Pulso Eterno | Generación de recurso | 5% | 15% | Siempre |

Las condiciones son banderas booleanas explícitas de escenario (afterDodge, area, summon, alternating). No se simulan duración, frecuencia real, control, invocaciones ni procs; una bandera verdadera aplica el efecto a toda la rotación de prueba y es un caso de sensibilidad, no una predicción del daño real. No se implementa todavía una propiedad de desbloqueo en rango 25.

XP determinista: coste de avanzar desde rango r = 20 + 2r. Por una Fisura Extrema completada, XP = floor((10 + tier) × (1,25 si dentro de tiempo, si no 1)). El comando riftXp asigna el premio a una gema legendaria suelta o insertada, cruza umbrales conservando sobrante hasta rango 100; en máximo el sobrante se descarta y no acepta más XP. Una fisura puede reclamarse sólo una vez en el estado actualizado, incluso si se cambia el ID de transacción. El evento y su tier deben provenir de una futura autoridad: el laboratorio no verifica que una partida haya ganado la fisura. Tasas candidatas.

## Validación ejecutada

Entorno temporal Node.js v22.16.0. Los 16 archivos ejecutables anteriores se contrastaron con hashes de Git de la entrega integrada (13 de 007C2 y 3 de 007D). Antes de implementar: 42/42. Después: 53/53, 11 nuevas, 0 fallos/omitidas. Las pruebas cubren los seis tipos ordinarios y tres familias por diez rangos (180 combinaciones), costes y límites, fallos atómicos, IDs duplicados, inserción/retirada, combinación, serialización, procedencia, elegibilidad legendaria, condición, XP, comparación con 007D, contribuciones y curación acotada.

El laboratorio usa los mismos 420 conjuntos de equipo generados en 007D y seis configuraciones pareadas: sin gemas, naturales con rubí rango 5, 15 rubíes rango 10, defensivas completas rango 10 (zafiro/diamante), mixtas (Coloso/Pulso/Abismo rango 100, rubíes y zafiros rango 10) con Abismo inactivo y activo. 2520 filas. Son configuraciones contrafactuales, no compras ni tiempos de adquisición. Rotaciones sintéticas de 007C2. En las 420 referencias sin gemas, DPS, vida y TTK coinciden con 007D dentro de tolerancia. Todos los 2520 escenarios sobreviven al golpe normal conectado físico y elemental modelado; no es una prueba de supervivencia en hordas.

| Dificultad | Sin gemas, mediana s | Naturales R5 | Ofensivo R10 | Mixto sin condición | Mixto con condición | Ofensivo en tres bandas |
|---|---:|---:|---:|---:|---:|---:|
| Maestro | 3,37 | 3,30 | 2,59 | 2,82 | 2,62 | 62/70 |
| TI | 3,57 | 3,51 | 2,75 | 2,98 | 2,78 | 58/70 |
| TV | 3,59 | 3,50 | 2,74 | 2,99 | 2,78 | 57/70 |
| TX | 3,45 | 3,37 | 2,67 | 2,90 | 2,71 | 58/70 |
| TXV | 3,58 | 3,53 | 2,79 | 3,02 | 2,82 | 56/70 |
| TXX | 3,80 | 3,76 | 2,95 | 3,20 | 2,98 | 41/70 |

Ofensivo completo: 332/420 en las tres bandas, frente a 20/420 sin gemas. Mediana de incremento de DPS pareado: +29,69% Maestro, +28,88% TXX. Mixto con condición: 307/420 en bandas; sin condición: 220/420. Naturales R5: 32/420. El perfil defensivo no cambia DPS, por diseño de las gemas elegidas. No se recomienda subir arbitrariamente el poder: poderes legendarios, sets y pasivas aún pueden añadir potencia y habrá que medir sus presupuestos conjuntamente. Sigue pendiente comparar estrategias de selección de equipo y coste de perfeccionamiento, además del balance jugable.

Reproducción desde raíz:
```sh
node --test tests/balance-v2/*.test.mjs
node tools/balance-v2/gems-lab.mjs summary > gems-summary.json
node tools/balance-v2/gems-lab.mjs rows > gems-rows.json
```
Dos ejecuciones de summary coinciden byte a byte. SHA-256 summary `dd82f5f8f750bbb7c57ae36af0551db878170afcffc030e6149c7b2e3fb70bbd`; rows `10f759c9b68a7bbc9820873cdad0e37e7951913c0f852ff226298ec227daf56d`. Código probado y publicado cotejado por blob SHA: gems.mjs `11d74efaa2ed206ba9454ff4abca47238768f8a1`, gems.test.mjs `9cc9daecc373e6baeb934ad2710ddd565981fbea`, gems-lab.mjs `0b2dbc6d76fddf118bd8dec3315a70f7f8e9bac3`.

Siguiente propuesta: laboratorio visual independiente de Loot 2.0 para generar/equipar/comparar/engarzarlo sin tocar el arranque del ARPG; después 007F economía y artesanos. La integración definitiva depende de la línea base física y de las tareas oficiales de persistencia y contexto.
