# Loot 2.0 — ARPG-007D, generador candidato

Base publicada main `2056861050b5b328ab3376dbc902fc1976887fc4` (PR #8 integrado), rama de entrega `feat/arpg-007d-loot-generator`. Laboratorio aislado. No cambia el motor ni el arranque, el guardado ni las curvas anteriores. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 en progreso.

## Contrato de generación

`lootContext()` copia y congela los campos escalares de procedencia y elegibilidad: encuentro, recompensa, fuente, nivel enemigo, índice de dificultad, clase activa, nivel jugador, Tormento desbloqueado y mayor Fisura. Los Tormentos exigen nivel 70 de encuentro y jugador y desbloqueo suficiente. `generateLoot(context, seed, ordinal)` produce un objeto congelado, con semilla y ordinal uint32. Algoritmo versionado FNV-1a sobre unidades UTF-16 y Mulberry32, sin Math.random ni DOM. ID por encuentro/recompensa/ordinal; repetir el mismo premio conserva el ID, incluso si se cambia semilla. La semilla y los datos del encuentro deberán proceder de una autoridad de juego futura. No hay entrega al inventario ni registro persistente de cobro: esto no es protección criptográfica ni demuestra que el motor impida reclamos duplicados. Las fuentes se registran pero todavía comparten la tabla ordinaria. Frecuencia de drops por enemigo, alijos garantizados y el contexto fraccional de Fisuras Extremas se calibrarán en Adventure/ARPG-008.

Catálogo: once familias de arma derivadas de main.js líneas 10–11, 1074, 1142–1143 y 1524; velocidades candidatas de Loot 2.0. Clases usan las claves de 007C (paladín con tilde). Seis bases restantes: casco, pecho, guantes, botas, anillo y amuleto. Las ranuras secundarias, hombros, segundo anillo, reliquia y talismán se aplazan por falta de contrato de presupuesto. Pesos por familia 20/45/25 (armas/armadura/joyería), normalizados a 90 al omitir especiales. Reparto uniforme dentro de las dos últimas familias. Todavía no se aplica una bonificación de dos manos ni equipo secundario. El adaptador `evaluateLootCharacter` verifica la clase y el requisito de nivel, y llama a `evaluateCalibrated` con APS de la base equipada. El campo `weapon` de piece es un dato histórico de compatibilidad con 007C, no el daño a mostrar. `baseWeaponDps` usa el ancla 0,50 de 007C2 y su presupuesto ofensivo; no volver a multiplicarlo por rareza. APS y afijos se evalúan en 007C2.

## Rareza, iLvl y calidad

| Dificultad | Común | Poco común | Épico | Legendario | Mítico | Primordial |
|---|---:|---:|---:|---:|---:|---:|
| Normal (candidato nuevo) | 60 | 30 | 9 | 1 | 0 | 0 |
| Difícil (candidato nuevo) | 50 | 32 | 14 | 3,8 | 0,2 | 0 |
| Experto (candidato nuevo) | 42 | 34 | 18 | 5,5 | 0,5 | 0 |
| Maestro | 35 | 35 | 22 | 7 | 1 | 0 |
| TV | 20 | 30 | 35 | 12 | 2,9 | 0,1 |
| TX | 10 | 25 | 40 | 20 | 4,8 | 0,2 |
| TXX | 5 | 15 | 45 | 28 | 6,6 | 0,4 |

Pesos por objeto emitido. Interpolación lineal por índice entre filas; eliminar pesos no elegibles y renormalizar. Legendario desde nivel 20, mítico desde 45, considerando el mínimo de nivel de encuentro y jugador. Primordial exige origen TV o superior, nivel 70 y desbloqueo de TV y Fisura 25. Su familia base se sortea proporcionalmente a los pesos legendario/mítico; no añade presupuesto propio. Ancestral condicional a legendario/mítico no primordial, en TI–V al 10%, luego +0,5 puntos porcentuales por Tormento hasta 17,5% en TXX. No elegible en campaña ni Maestro. No se implementan aún poderes, objetos únicos, sets, ni afijos secundarios: rareza y calidad representan sólo afijos principales en este laboratorio.

Techo de iLvl = nivel de encuentro en básicas, 70+3T en Tormento. Pesos 10/20/30/25/15 para techo−4/−3/−2/−1/techo, mínimo 1. Requisito de equipo = máximo de min(iLvl,70), mínimo de rareza y 70 si ancestral/primordial. Independiente de Paragon. El registro de origen conserva el iLvl original.

Smart Loot: 80% de los objetos seleccionan rama inteligente (arma compatible, excluye los otros dos atributos ofensivos y pondera el principal ×3 al elegir afijos); 20% catálogo general. No equivale a 80% exacto de objetos compatibles, porque la rama general también puede coincidir. Común 0–1 afijos, poco común 2, épico 3–4, legendario 4, mítico 4–5. Sin duplicados, con matriz de 007C2. Reparto inicial igual del presupuesto máximo entre afijos. Cada tirada q es uniforme en [0,35;0,90) ordinaria, [0,75;0,99) ancestral o 1 primordial. Puntos gastados = presupuesto/n × (0,5+0,5q), conversión mediante piece() de 007C, sin doble escalado. Esto es una decisión candidata para la primera generación y no reproduce automáticamente los rangos orientativos de afijos del diseño inicial. Se conserva el presupuesto sobrante sin asignar. `verifyLoot` regenera y compara la estructura de piezas de origen, incluida la serialización JSON. No valida todavía piezas modificadas por artesanía; 007E necesitará distinguir origen y modificaciones posteriores.

## Engarces

| Pieza | Naturales | Máximo final |
|---|---|---:|
| Arma, casco, anillo, amuleto | 0 (70%) o 1 (30%) | 3 |
| Pecho | 0/1/2/3 (40/30/20/10%) | 3 |
| Guantes y botas | 0 | 0 |

Los límites respetan la decisión del propietario, las probabilidades son candidatas. La generación inicial guarda naturalSockets y sockets con entradas nulas, no consume afijos ni presupuesto. No implementa añadir engarces, equipar gemas, sus bonificaciones, catalizadores, cobros ni gemas legendarias. Próxima entrega 007E.

## Pruebas y resultados reales

Node.js v22.16.0 en snapshot temporal: los 13 módulos, fixtures y pruebas anteriores se cotejaron con hashes Git de main. Suite previa 32/32 y suite ampliada 42/42 (10 nuevas), sin fallos. Matriz de 13.440 objetos (24 dificultades × 7 clases × 80), muestra estadística adicional de 40.000 en TXX, controles de niveles, integridad, presupuesto, procedencia congelada, compatibilidad, serialización, APS y engarces. El informe independiente genera 50.000 objetos en cada una de cuatro dificultades (semilla 20261201), con todas las rarezas dentro de cinco desviaciones típicas binomiales de su expectativa. Dos ejecuciones de cada informe coincidieron byte a byte.

| Dificultad | Legendarios | Míticos | Primordiales | Ancestrales (condicional) | Smart Loot | iLvl medio |
|---|---:|---:|---:|---:|---:|---:|
| Maestro | 3535 | 503 | 0 | 0/4038 | 39885/50000 | 68,1495 |
| TV | 6035 | 1464 | 45 | 715/7499 | 39903/50000 | 83,1485 |
| TX | 10023 | 2424 | 92 | 1508/12447 | 39887/50000 | 98,14492 |
| TXX | 14026 | 3334 | 199 | 3069/17360 | 39930/50000 | 128,14464 |

En TX: armas naturales 0/1 = 7883/3265; pecho 0/1/2/3 = 2455/1849/1205/641. Ningún engarce natural excede su límite en la matriz de pruebas. El porcentaje del presupuesto usado entre piezas con afijos varía de 81,27% (Maestro) a 82,09% (TXX).

El informe de equipo usa 10 configuraciones por clase y dificultad, 420 en total; primera pieza compatible por ranura, sin optimización, hasta 500 draws, nivel 70 y misma dificultad de origen y combate. No estima tiempo real de adquisición. Rotaciones sintéticas de 007C2; no simula juego real, hordas, fases ni curación.

| Dificultad | Mediana normal (s) | En las tres bandas | Sobrevive impacto físico y elemental estándar |
|---|---:|---:|---:|
| Maestro | 3,37 | 6/70 | 70/70 |
| TI | 3,57 | 6/70 | 70/70 |
| TV | 3,59 | 5/70 | 70/70 |
| TX | 3,45 | 2/70 | 70/70 |
| TXV | 3,58 | 1/70 | 70/70 |
| TXX | 3,80 | 0/70 | 70/70 |

20/420 configuraciones entran en las tres bandas; las 420 superan el control de golpe individual. El tiempo mediano supera la banda normal de 1–3 s, diferencia esperable frente al equipo ideal máximo de 007C2. No se ajustan las curvas ni se añade poder artificial. Medir selección de equipo, mejoras, gemas y poderes antes de recalibrar.

Comandos desde raíz (sin dependencias):

```sh
node --test tests/balance-v2/*.test.mjs
node tools/balance-v2/loot-lab.mjs frequencies > frequencies.json
node tools/balance-v2/loot-lab.mjs loadouts > loadouts.json
node tools/balance-v2/loot-lab.mjs summary > summary.json
```

SHA-256: frequencies 8b0cd1c98566d77e4c0ae2dc64ebee47db29b1cdb563483b21262254ba17f6ec; loadouts d19c1de7a1cff145ba899471668c8f911865c89304cffac6c82bee9345bcaf88; summary f3ed76457f4a8329bce25d4b08137613af11619796cde4f995d025d42957b046. Las pruebas de juego y de autoridad persistente quedan pendientes. Siguiente 007E: conservar procedencia y admitir modificaciones verificables de engarces, gemas y presupuesto de poder, sin integrar al motor.

## ARPG-007E — Taller, engarces y gemas

La [especificación 007E](ARPG-007E.md) amplía este contrato con un envoltorio versionado que conserva el objeto de origen, operaciones puras, costes y seis gemas ordinarias y seis legendarias. Los engarces naturales de 007D siguen intactos; el máximo final es tres por pieza compatible. Se registra el presupuesto de gemas por separado y la calibración pareada, sin integración al motor.

## ARPG-007F — Economía y fabricación

[ARPG-007F.md](ARPG-007F.md) añade ingresos, materiales, fabricación, desmantelamiento y mejoras con historial de operaciones reproducible, preservando objeto original y engarces. Costes y presupuestos candidatos; sin autoridad ni integración al juego.

## ARPG-007G1 — Poderes legendarios y objetos únicos

[ARPG-007G1.md](ARPG-007G1.md) amplía el generador por metadatos derivados versionados, con 21 identidades, tiradas por calidad y presupuesto de poder separado. Conserva origen, afijos, engarces e historial artesanal. Los efectos condicionales son escenarios de laboratorio; sets y Cubo quedan pendientes.

## ARPG-007G2 — Sets

[ARPG-007G2.md](ARPG-007G2.md) amplía la derivación de identidades con diez sets, excluyentes de únicos, obtenibles sobre piezas 007D elegibles sin cambiar origen ni afijos. Tres umbrales acumulativos (2/4/6) reservan hasta 60 de los mismos 100 puntos de poderes 007G1; únicos conservan prioridad. Gemas y estrellas siguen separadas. Los efectos son estadísticas de escenario. Cubo reservado para 007G3.

## ARPG-007G3 — Cubo de resonancias

[ARPG-007G3.md](ARPG-007G3.md) añade biblioteca de 21 poderes extraíbles canónicos (una asignación por arma, armadura y joyería), eco de 70% del máximo, recetas transaccionales de ascensión, transmutación y destilación. Conserva la prioridad de únicos y sets y usa el restante del mismo techo de 100 puntos; duplicado físico bloquea eco. Las gemas y estrellas conservan sus sistemas. Sin autoridad/persistencia real, integración al motor ni eventos de combate.

## ARPG-007H — Auditoría de equipo y progreso integrado

[Informe y reproducción](ARPG-007H.md): generación de pools válidos por clase/calidad, selección local con gemas máximas, estrellas, únicos, sets y Cubo; 350 builds sin exceder reserva de 100, 49 escenarios económicos con operaciones y cotizaciones reales. La progresión en horas se modela con supuestos explícitos, no con tasas jugables. No se modifican tablas, costes ni generador históricos: investigar obtención de gemas de rango alto y adquisición de piezas antes de calibrar economía en juego.
