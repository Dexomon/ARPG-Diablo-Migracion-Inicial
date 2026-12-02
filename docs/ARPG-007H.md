# ARPG-007H — Auditoría integral de Balance/Loot 2.0

**Estado:** candidato aislado para revisión, no balance activo del juego. Fecha: 2026-12-02 (Argentina). Base: `main` en `7aa5c5a39f2311efc21b8b7fa89dc0579ccc7406`, PR #15 integrado; rama `feat/arpg-007h-integrated-audit`. No se modifican el motor, los evaluadores históricos, el laboratorio visual ni guardados.

## Contrato y reproducción

- `js/balance-v2/audit.mjs`: recomposición desde el evaluador G3, con las mismas piezas materializadas, Paragon y fuentes de gemas/estrellas/únicos/sets/Cubo. El control 0,50 reproduce atributos brutos, efectivos y desglose de G3. `auditStats(prepared, anchor)` prueba un ancla de arma sin alterar el estado. `evaluateAuditCandidate(prepared)` propone 0,55 **sólo a nivel 70**; niveles anteriores conservan 0,50. No conecta este candidato a producción.
- `tools/balance-v2/integrated-audit.mjs`: banco reproducible, sin dependencias externas; semillas 20261202 (ajuste) y 20261207 (comprobación independiente). Genera objetos reales de `generateLoot`, filtra compatibilidad/calidad; mínimo ocho piezas por ranura y máximo 16 conservadas, hasta 200.000 tiradas por pool. Ordena por heurística, conserva cinco, recorre ranuras dos veces y familias del Cubo una vez. Las asignaciones finales se ejecutan mediante transacciones G3. Optimización local, no óptimo global ni probabilidad de conseguir un equipo.
- 7 clases × 2 semillas × 7 escenarios × 3 perfiles = **294 builds** de siete ranuras a nivel 70. Escenarios: Maestro ordinario; Tormento X y XX, cada uno ordinario, ancestral y primordial. Objetivos: ofensivo maximiza log(DPS); defensivo maximiza log(mínimo EHP físico/elemental); equilibrado pondera 55/45 ambos. Se usa el mismo ancla al comparar equipos. Sin Paragon en la matriz (paridad con Paragon comprobada en prueba unitaria).
- Todas llevan cinco estrellas por pieza y 15 gemas (12 ordinarias R10 y tres legendarias R100 distintas: arma, casco, pecho), escenarios explícitos propios de clase. Las gemas y el historial de estrellas se materializan como fixtures válidas de estado final, no representan recursos ganados. Se cotizan/ejecutan las operaciones de mejora por separado. El catálogo del Cubo desbloquea mediante extracción real los nueve poderes compatibles de cada clase (dos propios y siete universales).
- 56 builds dirigidas: 7 clases × TX/TXX × cuatro composiciones (6 propio+Cubo, 4 propio+2 viajero+Cubo, 6 propio+único+Cubo, 2 propio+único+Cubo). Usan objetos obtenidos mediante las funciones de muestra y generación, con los mismos máximos; no cuentan para elegir ancla. 70 controles de campaña: siete clases × dos semillas × niveles 1, 20, 35, 50, 69; equipo seleccionado entre seis candidatos por ranura (nivel 1 sólo arma), sin mejoras máximas.
- La puerta `validateRows` exige 350 filas únicas y todas las combinaciones, origen validable, equipo compatible, calidad objetivo, siete IDs distintos, 15 gemas de rangos correctos, cinco estrellas declaradas, mejora de objetivo no negativa, métricas finitas, suma de reserva y máximo 100 puntos aun cambiando condiciones. Ninguna fuente se añade dos veces.

```sh
node --test tests/balance-v2/*.test.mjs
node tools/balance-v2/integrated-audit.mjs rows > /tmp/arpg-007h-rows.json
node tools/balance-v2/integrated-audit.mjs report /tmp/arpg-007h-rows.json > /tmp/arpg-007h-report.json
node tools/balance-v2/integrated-audit.mjs campaign > /tmp/arpg-007h-campaign.json
```

También se admite `summary` o `economy`, con o sin el archivo de filas. `report` sin archivo genera la matriz desde cero. `rows` incluye origen completo del equipo, gemas, estrellas, asignaciones del Cubo, presupuesto/capas, candidatos, impactos y métricas; no se versiona el JSON masivo. El informe contiene agregados, escenarios de economía individuales y controles de campaña.

## Métricas y calibración

Rotación sintética de 120 s, modo mixto, 90% de disponibilidad (nivel 1 básico, 100%). DPS de un objetivo; TTK = vida/DPS (no se considera encaramiento, invulnerabilidad, fases, exceso de daño o movimiento). Banda normal 1–3 s, élite 8–20 s, jefe 45–120 s. Jefe de acto separado, no criterio de selección. EHP físico/elemental según defensa de 007B; impactos estándar conectados y esperados con bloqueo/esquiva. Sobrevivir **un** impacto de cada tipo no significa sobrevivir a una secuencia de ataques. Se mide también 60% disponibilidad, rotación multi, y curación teórica de sustituir una gema por amatista R10 (APS, coeficiente 0,5).

Elegimos ancla minimizando la media de distancia logarítmica cuadrada a las tres bandas sobre 147 builds de ajuste, llevando cero si el TTK está dentro. Desempate por cercanía al 0,50. Se conserva equipo, defensa, costes y presupuesto idénticos; no se sintoniza con el holdout.

| Ancla | Dentro (ajuste /147) | Rápidas | Lentas | Error medio |
|---:|---:|---:|---:|---:|
| 0,40 | 87 | 0 | 60 | 0,016733 |
| 0,45 | 107 | 0 | 40 | 0,004448 |
| 0,50 | 128 | 3 | 16 | 0,000842 |
| **0,55** | **134** | 8 | 5 | **0,000397** |
| 0,60 | 120 | 27 | 0 | 0,001804 |
| 0,65 | 96 | 51 | 0 | 0,006060 |

| Matriz | Dentro base → candidata | Normales / élites / jefes mediana candidata (s) | Error base → candidato |
|---|---:|---:|---:|
| Ajuste | 128 → 134 de 147 | 2,08 / 11,35 / 56,74 | 0,000842 → 0,000397 |
| Comprobación | 127 → 136 de 147 | 2,08 / 11,36 / 56,79 | 0,000872 → 0,000152 |
| Total | **255 → 270 de 294** | — | — |

El DPS sube 10% y el TTK baja 9,09% para equipo fijo; HP, EHP y pérdida por impacto no cambian. En las 294 builds el peor golpe conectado de jefe es 31,30% de la vida; todas sobreviven cada impacto estándar normal y jefe (físico o elemental por separado). Ajuste imperfecto: 14 demasiado rápidas y 10 lentas en la matriz candidata. En Maestro y Arcanista se reduce el número dentro de bandas; no se propone buff/nerf particular con sólo dos semillas.

| Clase | Dentro base → candidata (/42) | TTK jefe mediano candidato (s) |
|---|---:|---:|
| Guerrero | 34 → 37 | 52,91 |
| Cazador | 39 → 40 | 56,70 |
| Arcanista | 35 → 34 | 53,14 |
| Paladín | 37 → 40 | 58,22 |
| Asesino | 40 → 41 | 57,46 |
| Nigromante | 36 → 39 | 57,82 |
| Monje | 34 → 39 | 58,34 |

### Campaña: no extender el candidato globalmente

| Nivel | Dentro base → 0,55 hipotético (/14) | TTK normal base → hipotético (s) |
|---:|---:|---:|
| 1 | 14 → 14 | 2,80 → 2,55 |
| 20 | 11 → 4 | 1,70 → 1,54 |
| 35 | 14 → 14 | 2,13 → 1,93 |
| 50 | 13 → 14 | 2,48 → 2,26 |
| 69 | 3 → 11 | 3,21 → 2,92 |

Se conserva la curva histórica de campaña: el candidato global empeora nivel 20 y el control 69 necesita otra investigación. Las 70 configuraciones sobreviven al impacto normal de ambos tipos.

## Sinergias (0,50, comparaciones pareadas)

Las capas comparan las mismas piezas: `bare` (sin gemas, sin estrellas, sin Cubo, condiciones falsas; conserva efectos incondicionales de equipamiento), `gemOnly`, `starGem`, `noCube` (condiciones de clase), `full`, `off` (condiciones falsas con Cubo), `ceiling` (todas verdaderas, techo hipotético, no uptime real). No atribuir toda la diferencia a un único mecanismo.

| Configuración | Builds | Presupuesto máx. | Con Cubo efectivo | Con único | Con set |
|---|---:|---:|---:|---:|---:|
| Optimizada | 294 | 100 | 131 | 240 | 49 |
| 6 propio + Cubo | 14 | 100 | 14 | 0 | 14 |
| 4 propio + 2 Viajero + Cubo | 14 | 90 | 14 | 0 | 14 |
| 6 propio + único + Cubo | 14 | 100 | 0 | 14 | 14 |
| 2 propio + único + Cubo | 14 | 85 | 14 | 14 | 14 |

El gasto se reserva incluso si la condición no está activa; ninguna combinación debe superar 100. En las 14 builds de 6 set + único el límite y el bloqueo de duplicados dejan al Cubo sin gasto activo; no es un fallo de asignación. Quitar cuatro piezas de set permite combinación válida de las tres familias de fuentes. Mayor aumento DPS observado entre full y bare optimizadas: +52,58%; techo condicional vs off: +29,62%; mayor incremento EHP elemental full vs bare: +52,86%. No demuestra que estas diferencias aparezcan en juego real.

## Economía: sensibilidad y progresión

49 escenarios (perfil equilibrado, semilla de ajuste; siete clases × siete escenarios). Se ejecutan 35 operaciones de estrella por build, engarces por materiales hasta 15, tres extracciones y una de cada receta especial (ascensión, transmutación, destilación); se cotizan siete fabricaciones por ranura (no garantizan obtener estas piezas). El coste en oro/materiales/dust no compra directamente esas piezas, rangos ni mejoras de calidad; las transacciones parten de fondos de prueba acotados suficientes. El coste de recetas es neto de la ganancia de destilación. No incluye reencantamientos o reforjas repetidas ni adquisición del insumo; sus contratos previos conservan las pruebas de ARPG-007F.

| Origen de ordinarias para 12 gemas R10 | Insumos del mismo rango (por tipo compatible, repartidos) | Combinaciones | Oro |
|---|---:|---:|---:|
| R1 | 236.196 | 118.092 | 17.708.400 |
| R5 | 2.916 | 1.452 | 795.600 |
| R8 | 108 | 48 | 39.600 |

Tres legendarias R0→100: 11.900 XP por gema, 137 XP por fisura 100 en tiempo, 87 fisuras por gema, 261 total **si siempre se completa en tiempo y se elige una gema por fisura**. No se mide nivel de fisura 100 con los enemigos de zona; el coste XP es independiente, el tiempo combinado es un escenario hipotético que supone el ritmo de zona. No es un pronóstico de la duración de progresión jugada.

El paquete modelado incluye estrellas, engarces, siete cotizaciones de fabricación, tres extracciones, tres recetas especiales y combinar 12 ordinarias desde R8. `incomeQuote` real por actividad; sin saldo inicial. Una liquidación por normal/élite/jefe/fisura; duraciones supuestas TTK de zona (control 0,50 con equipo final) + 4/10/30 s respectivamente y para fisura 10 normales + 3 élites + 1 jefe + 90 s. Se informa el máximo (no suma) entre actividades necesarias para cada moneda y, sólo en ruta fisura, la cantidad para XP. Si no genera una moneda necesaria, el tiempo es nulo (ruta insuficiente). El informe no incluye el tiempo de obtener equipo, gemas iniciales ni catalizadores. Modelo deliberadamente favorable al jugador que ya tiene DPS final; no es la curva de duración desde nivel 1. No hay tasa de botín por minuto observada.

| Dificultad/calidad | Oro mediano del paquete | Fisuras por XP/recursos | Horas hipotéticas medianas |
|---|---:|---:|---:|
| Maestro ordinaria | 591.000 | 261 | 14,85 |
| TX ordinaria | 1.332.300 | 261 | 15,65 |
| TXX ordinaria | 2.331.675 | 261 | 16,26 |
| TX ancestral | 1.354.685 | 261 | 15,01 |
| TXX ancestral | 2.333.135 | 261 | 15,63 |
| TX primordial | 1.343.100 | 261 | 15,08 |
| TXX primordial | 2.334.350 | 261 | 15,57 |

Oro es el cuello de botella de recursos en la ruta fisura; XP legendaria domina el total bajo estos supuestos. Normales/élites solos no permiten financiar el paquete por materiales faltantes. Boss/fisura sí pueden aportar todos; la ruta exclusivamente jefe no aporta XP legendaria. No cambiar costes todavía: validar cadencia real, distribución de rangos de gema, nivel de fisura accesible, porcentaje de completadas en tiempo y coste de adquisición de primordiales. Prioridad: evitar exigir 236.196 gemas R1; diseñar/medir fuentes endgame de rangos superiores antes de decidir rebalancear combinación o XP.

## Resultados por etapa y perfil

Medianas de la propuesta 0,55 (DPS y EHP en puntos, redondeados; 42 configuraciones por fila).

| Etapa/calidad | Dentro base → candidata | DPS | HP | EHP físico / elemental | TTK normal / élite / jefe (s) |
|---|---:|---:|---:|---:|---:|
| Maestro ord. | 34 → 33 | 3.948 | 5.506 | 7.764 / 7.460 | 1,89 / 10,32 / 51,60 |
| TX ord. | 35 → 37 | 32.616 | 17.337 | 36.678 / 34.318 | 2,13 / 11,63 / 58,13 |
| TXX ord. | 31 → 36 | 287.950 | 77.410 | 199.029 / 164.231 | 2,25 / 12,26 / 61,32 |
| TX anc. | 38 → 40 | 35.406 | 17.823 | 38.947 / 36.033 | 1,96 / 10,71 / 53,55 |
| TXX anc. | 37 → 42 | 303.824 | 79.968 | 212.688 / 170.150 | 2,13 / 11,62 / 58,12 |
| TX prim. | 42 → 40 | 34.940 | 17.860 | 40.441 / 36.326 | 1,99 / 10,85 / 54,26 |
| TXX prim. | 38 → 42 | 304.195 | 79.618 | 216.775 / 173.420 | 2,13 / 11,61 / 58,05 |

| Perfil | Dentro base → candidata (/98) | TTK jefe mediano candidato (s) | Peor golpe jefe conectado (% HP) |
|---|---:|---:|---:|
| Ofensivo | 95 → 84 | 49,55 | 31,30% |
| Equilibrado | 98 → 98 | 56,45 | 17,94% |
| Defensivo | 62 → 88 | 72,44 | 17,69% |

El resultado agregado **no** garantiza mejora universal: el perfil defensivo gana 26 configuraciones dentro de bandas, el ofensivo pierde 11 y el equilibrado mantiene 98. El ancla es una propuesta de compromiso, no una corrección de habilidades. En el escalón siguiente sin cambiar equipo, 122/168 builds dentro de bandas y 168/168 sobreviven cada impacto normal y jefe. Jefe de acto: peor impacto conectado 34,78% de HP entre optimizadas.

| Calidad | Mediana/máximo tiradas por pool | Mejoraron objetivo | DPS gemas / estrellas / condición / Cubo (medianas incrementales) | EHP elemental total (mediana full vs bare) |
|---|---:|---:|---:|---:|
| Ordinaria | 93 / 141 | 126/126 | +16,73% / +4,10% / +3,24% / +3,08% | +44,64% |
| Ancestral | 2.194 / 3.915 | 83/84 | +16,50% / +3,98% / +6,20% / 0% | +38,66% |
| Primordial | 31.974,5 / 59.457 | 82/84 | +16,26% / +3,92% / +6,81% / 0% | +38,46% |

19.447 evaluaciones de búsqueda, 291/294 objetivos estrictamente mejorados frente a la selección inicial y ninguno peor. Los primordiales tienen tiradas perfectas dentro de su presupuesto, no un multiplicador adicional a los ancestrales: un ancestral seleccionado puede superar a un primordial de iLvl/base/afijos distintos. El número de tiradas del pool ilustra el coste de construir el banco, **no** el tiempo real de adquisición. En 10/294 optimizadas y 14/14 dirigidas de 2 piezas + único + Cubo conviven gastos positivos de los tres sistemas. Las 56 dirigidas están dentro de las bandas con 0,55 y sobreviven el golpe estándar de jefe; máximo 21,93% HP.

Disponibilidad 60% frente a 90%: caída mediana de DPS de aproximadamente 33,6% por calidad. Multi frente a mixto afecta entre −13,14% y 0% del DPS sintético por objetivo (mediana cero; no suma daño a varios enemigos). Al reemplazar una gema por una amatista R10, curación teórica observada 0,0375–0,0963% HP/s; sin cronología de recepción de daño. El límite de mitigación física se aplica en 132/350 filas full y elemental en 128/350 (considerando claves del desglose bruto/efectivo); no se incrementa el cap.

Ejemplos reproducibles del perfil equilibrado TXX primordial, semilla 20261202, equipo fijo. El conjunto de identidades exactas, procedencia, gemas y asignaciones está en `rows`; las siete muestras no se seleccionaron para imponer uso del Cubo.

| Clase | DPS 0,55 | EHP elemental | TTK jefe (s) | Puntos reservados |
|---|---:|---:|---:|---:|
| Guerrero | 341.226 | 174.742 | 51,75 | 90 |
| Cazador | 311.645 | 185.433 | 56,66 | 100 |
| Arcanista | 307.679 | 172.967 | 57,39 | 100 |
| Paladín | 299.604 | 183.078 | 58,94 | 90 |
| Asesino | 306.138 | 178.533 | 57,68 | 90 |
| Nigromante | 304.021 | 175.332 | 58,08 | 90 |
| Monje | 292.611 | 167.653 | 60,34 | 100 |

En esas siete muestras no se asignó un poder del Cubo: el presupuesto y las identidades equipadas no permitieron una mejora del objetivo durante la búsqueda; no implica que el Cubo sea inútil. Las composiciones dirigidas prueban explícitamente su funcionamiento. En los 49 perfiles económicos, la ruta fisura requiere 72–98 liquidaciones sólo por recursos y la ruta jefe 155–196; 98 rutas (normal/élite) son insuficientes por monedas faltantes.

## Verificación y pendientes

- Base de 53 archivos cotejada por SHA contra main; el diff de G3 a merge #15 no contiene cambios.
- Node v24.22.3: control antes de cambios 92/92; suite final **98/98**, seis pruebas nuevas, 0 fallos/omitidas. Pruebas: paridad G3 y alcance de ancla, determinismo de tres perfiles sobre pool primordial, validación de matriz/duplicados/presupuesto, selección de ancla, cotización/ingresos/rutas insuficientes, costes de estrellas y gemas contra transacciones reales, 70 controles de campaña.
- Ejecución del banco: 350/350 filas aceptadas, 49 escenarios económicos, 70 de campaña, 19.447 evaluaciones de búsqueda; primera ejecución y segunda conservan los agregados base y los costes económicos exactamente. Un fallo intermedio de validación del wrapper de engarces se corrigió reconstruyendo con `socketedItem`; la ejecución final completa pasó.
- SHA-256 de JSON de filas: `32ef70768c7fc8c987214799a9bc06223e6144468f9bd727a24144f9c0443ea2`; informe: `261c1218af2e2395774853f46944a542575c5aee46fcfa46c60ae0f048dc9a79`. Los hashes corresponden al entorno arriba indicado, no son un requisito de igualdad bit a bit entre distintas versiones de Node.
- Se preserva el laboratorio visual y sus pruebas de contrato; no se ejecutó smoke real de navegador en esta entrega (sin cambios UI, Chromium ausente en G3). Pendientes Live Server físico y motor real: cadencia de habilidades, tiempos efectivos de encuentros, gemas y botín por actividad, comportamiento al pulsar habilidades y supervivencia a secuencias. La autoridad e idempotencia persistente de recompensas/crafting/cubo requieren diseño.
- Próximo paso propuesto: plan de integración gradual y prueba jugable con adaptador aislado, telemetría local de rotaciones y recompensas; contrastar especialmente ofensivos en Maestro/Arcanista, nivel 20/69, caps y disponibilidad de gemas altas. No habilitar la economía en el motor ni cerrar ARPG-007 antes de validación. ARPG-001B pendiente; ARPG-002 bloqueada.
