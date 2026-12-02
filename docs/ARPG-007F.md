# ARPG-007F — Economía y fabricación 2.0 (candidato)

Base main `861977ea418205d2d46fddbae0da679f719f5fec`, PR #11 integrado. Rama `feat/arpg-007f-economy`. Entrega aislada; no se cambia el motor, su arranque, estilos, guardados, ni módulos históricos de Balance 2.0 y Loot 2.0. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 abierta.

## Contrato

El nuevo módulo js/balance-v2/economy.mjs comparte la billetera de oro y polvo de 007E y añade metal, esencia y fragmentos (metal/essence/shards). No son todavía materiales regionales ni hay tasas de obtención reales. La sesión del laboratorio añade 120 metal, 80 esencia y 40 fragmentos a las provisiones ficticias anteriores. No se cobra por generar botín de prueba; la economía se aplica a las operaciones de forja.

economyTransact valida el estado de taller, el historial de mejoras y los enteros seguros no negativos. Opera sobre copia, devuelve estado nuevo, congelado, y coste o ingreso. Al fallar no altera la entrada. IDs de transacción y de reclamo impiden duplicación sobre el estado actualizado. El laboratorio genera IDs por contador de sesión, y la semilla de reforja/fabricación combina la semilla del escenario con ese contador. No hay prueba de autoridad de una actividad ganada, control de concurrencia ni persistencia. Un cliente que restaure o manipule un estado antiguo puede eludir los recibos: integración futura mediante ARPG-003/008 y comandos de autoridad.

La pieza original 007D y su envoltorio de engarces 007E se conservan. El historial por ID de pieza (máximo 100 operaciones, candidato para acotar la evaluación) permite reproducir afijos y estrellas con materialize. Un historial huérfano o duplicado es inválido. No acredita criptográficamente el pago de cada operación. El comparador y la evaluación reutilizan las aportaciones de gemas validadas por evaluateGemCharacter y recalculan las piezas efectivas vía piece/evaluateCalibrated, sin duplicar afijos, gemas ni escalado. Sin modificaciones, el evaluador histórico se usa directamente.

## Ingresos

Con contexto 007D elegible, oro = round((15 + 3L) × multiplicador de oro de difficulty × unidades de actividad). L es el nivel de encuentro, no Paragon. Unidades candidatas: normal 1, élite 3, minijefe 6, jefe 12, contrato 15, alijo 10, fisura 24, fisura extrema 30. Metal ceil(unidades/3), esencia floor(unidades/6), fragmentos floor(unidades/12), polvo floor(unidades/8). Sin dependencia de Paragon ni de equipo. La interfaz simula un nuevo reclamo por clic, no verifica el progreso de una partida. El botón de generar piezas no cobra ingresos de actividad automáticamente.

## Desmantelamiento

Consume una pieza desequipada y con engarces vacíos, sin devolución del coste de mejoras, estrellas o engarces añadidos. Obliga a retirar las gemas antes. Borra el historial de la pieza. No se duplica una pieza destruida. Índice de rareza k=0..4 (común a mítico), calidad q=0 ordinaria, 1 ancestral, 2 primordial. Se usa el iLvl y la rareza base de origen:

- Oro: 10+iLvl×(k+1).
- Metal: 1+floor(k/2).
- Esencia: 1+q si k≥2, si no 0.
- Fragmentos: 1 si k≥3, si no 0.

No hay venta, intercambio ni conversión de oro a materiales. Descartar en el laboratorio sigue siendo diferente de desmantelar (sin ingreso); elimina también el historial.

## Fabricación dirigida y mejoras

Fabricar una ranura concreta genera con generateLoot en el contexto aplicado, fuente alijo y rewardId craft/ID de transacción. Busca la primera pieza de esa ranura compatible con la clase en hasta 512 tiradas deterministas. Sólo entrega una pieza; si no hay resultado compatible no cobra. No altera la elegibilidad de rarezas ni crea iLvl superior a lo permitido; la probabilidad condicional por ranura/clase puede diferir de la tabla general. No garantiza legendario, calidad ancestral ni base de arma específica. No se implementa todavía fabricación dirigida por set, único o poder legendario.

Coste de fabricación = round((500+60L)×(1+0,03×max(0,techo iLvl−70))) oro + 8 metal + 4 esencia + 2 fragmentos. El techo de las básicas es 70 para esta fórmula, el objeto real mantiene el techo de encuentro de 007D. Fabricar y desmantelar no recupera el coste: máximo retorno por pieza 3 metal, 3 esencia, 1 fragmento y 660 oro en iLvl 130. Para todos los niveles y techos admisibles, el oro de fabricar excede 10+5×techo efectivo (en básicas techo efectivo L; en Tormento L=70 y techo≤130). No se promete ausencia de ciclos en sistemas futuros.

Definir B(i)=round((500+40i)×(1+0,03×max(0,i−70))).

- Estrellas: máximo 5. La siguiente cuesta B(i)×(n+1) oro, 3×(n+1) metal y n+1 esencia, n estrellas actuales. Por estrella: arma +0,5% daño aditivo de habilidades; anillo/amuleto +0,5% daño aditivo general; cuatro armaduras +1% vida. Aporte por fuente estrella separado del presupuesto de afijos. A equipo completo de siete piezas con 5 estrellas: +7,5 puntos porcentuales aditivos de daño para habilidades, +20 puntos porcentuales vida, antes de otros modificadores. No es aumento directo de DPS de 7,5%. Conserva iLvl, calidad, afijos y gemas.
- Encantamiento: reemplaza el tipo de un afijo existente por otro compatible con ranura y no duplicado; conserva puntos, tirada y máximo, reconvierte con piece. El primer encantamiento bloquea la posición editable, sólo esa posición puede volver a encantarse. Coste B(i)×(2+encantamientos previos) oro + 3 esencia + 1 fragmento. Sin garantía de que la nueva estadística sea mejor para la build.
- Reforja: B(i)×4 oro + 6 metal + 6 esencia + 2 fragmentos. Conserva afijo encantado, estrellas, rareza, calidad, iLvl, engarces y gemas. Regenera tipos compatibles sin repetir y tiradas del resto según rangos de 007D, usando semilla explícita. Los primordiales conservan tirada perfecta. No garantiza mejora; puede producir un resultado igual, incluso si sólo hay un afijo bloqueado (límite actual, no se optimiza aún cotización para no-op). No se fuerza Smart Loot en afijos reforjados. Requiere al menos un afijo original.

## Laboratorio visual

Panel 05 Forja y economía: saldo compartido, recompensa simulada, costes o devoluciones, estrellas, encantamiento, reforja, desmantelamiento, selección de ranura para fabricación. Inspector muestra afijos efectivos y tiradas, posición encantada y estrellas. Comparador usa cambios efectivos. Conserva todos los controles del Joyero, ahora panel 06. Sin dependencias nuevas. Se conservan estilos responsivos del PR #11.

## Evidencia

Snapshot temporal Linux Node 22.16.0. Se cotejaron los 25 archivos ejecutables/de interfaz de la base con sus SHA de GitHub. Regresión inicial 59/59, final 66/66 (7 nuevas). Un primer control del comparador de la misma pieza detectó cambio de orden del desglose al reinsertarla; se corrigió conservando el orden del equipo activo. Suite final sin fallos ni omitidas. 168 ciclos de fabricar/desmantelar (7 clases × 24 dificultades, nivel 70, ranura alternada) sin ganancia de oro/materiales, compatibilidad e integridad de origen verificadas. También se comprobaron reintentos, saldos insuficientes, desbordamientos, bloqueo de encantamiento, máximos, determinismo de reforja, conservación de gemas y serialización de historial. No se prueban todavía ciclos de otras economías no implementadas.

| Escenario nivel 70 | Oro por fisura simulada | Oro por fabricación dirigida |
|---|---:|---:|
| Normal | 5400 | 4700 |
| Maestro | 8100 | 4700 |
| TI | 8910 | 5123 |
| TV | 12150 | 6815 |
| TX | 16200 | 8930 |
| TXV | 20250 | 11045 |
| TXX | 24300 | 13160 |

Todas estas fisuras aportan 8 metal, 4 esencia, 2 fragmentos y 3 polvo; una fabricación consume los tres primeros recursos. No hay aún tiempo medido por actividad, por lo que no se puede afirmar rentabilidad por hora. Para un arma iLvl 99 del escenario inicial (24 objetos, Guerrero 70 TX, semilla 20261201), cinco estrellas cuestan 125100 oro, 45 metal, 15 esencia; DPS sostenido 20728,77 → 21050,50 (aprox. +1,55%). No se recalibran las curvas ni se cambia el presupuesto de afijos.

Chromium 144.0.7559.96: mismo harness offline del PR #11, recorridos completos en 1440×900, 390×844 y 320×720. Se verificó la regresión de generación/engarzado/gemas y las seis operaciones económicas, incluidos cambios en saldos, cantidad de piezas, estrella y afijo encantado después de reforja. Sin errores JS ni scroll horizontal de documento. No se volvió a intentar HTTP loopback (bloqueado en 007LAB); Live Server y dispositivos físicos pendientes. No hay validación de accesibilidad completa.

```sh
node --test tests/balance-v2/*.test.mjs
node --check loot-lab/app.mjs
# Opcional, con Playwright Python y Chromium disponibles:
python tools/balance-v2/visual-smoke.py
```

Hashes de los seis archivos probados: economy.mjs f6bdde30baa83a0470d5503fee0901f64e6e88d2; model.mjs c4c009e65f78be0c196912380ee9dc24b3946eea; index.html bf42c7ffe5c6eea60033d35e23e59bdd2b52df0b; app.mjs 2ee5234b92fd06befcd0d65970e86813a17ee5b8; economy.test.mjs 661fd95ccb1de32cc5f8d6859ba99dfde18f7460; visual-smoke.py 9a69e24ae90e16dfd672d84b700a67b728ce6cb5.

## Continuación

Revisar costes y adquisición según actividad y tiempo real; integrar el presupuesto de estrellas/gemas con poderes legendarios, sets y Cubo en una siguiente subentrega. Quedan pendientes materiales regionales, fabricación por recetas especiales, autoridad de transacciones, tasas reales y puesta en juego. No cerrar ARPG-007 completo ni desbloquear 002 hasta validar sus dependencias.
