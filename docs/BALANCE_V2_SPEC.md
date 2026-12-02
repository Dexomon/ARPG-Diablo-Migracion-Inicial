# Balance 2.0 — Núcleo matemático y encuentros candidatos

Revisión del 2026-12-02. El [núcleo](../js/balance-v2/core.mjs) exporta funciones puras para el laboratorio de [Balance 2.0](BALANCE_V2.md). El archivo `.mjs` permite usar importaciones explícitas en Node sin configurar un gestor de paquetes ni cambiar el tipo de los scripts clásicos. Sus únicas entradas son los argumentos; los objetos de salida pertenecen al llamador.

## Decisiones de diseño

La campaña tiene regiones fijas, nivel máximo 70 y un objetivo de 12 a 18 horas, con hordas rápidas y jefes tácticos. En endgame se prevén versiones avanzadas de las regiones, cuatro dificultades básicas más veinte Tormentos, Paragon sin tope de diseño y con rendimiento decreciente. El objetivo es botín moderado, mejoras permanentes limitadas mediante Renacer y un modo Aventura inspirado en Diablo III. Las tasas reales de botín, los tiempos de combate y las mejoras de Renacer requieren diseño y medición posteriores.

## Contrato de las curvas

| Función y dominio inclusivo | Salida y unidades |
|---|---|
| `referencePower(L)`, nivel 1–70 | `dps = 20 × 1,065^(L−1)` en puntos de daño por segundo; `health = 130 × 1,05^(L−1)` en puntos de vida. Referencias para calibración. |
| `difficulty(index)`, índice 0–23 | De 0 a 3: Normal, Difícil, Experto, Maestro. Ternas de multiplicadores `(health, damage, xp)`: (1; 1; 1), (1,35; 1,15; 1,15), (1,70; 1,30; 1,30), (2,20; 1,50; 1,50). Desde 007B, el multiplicador de oro por índice es 1, 1,15, 1,30 y 1,50, respectivamente. El techo de iLvl es 70. La futura generación en campaña deberá usar el nivel de encuentro para decidir el iLvl efectivo. |
| `difficulty(index)`, índices 4–23 | `T = index−3`, de I a XX. Multiplicadores de vida `2,2 × 1,25^T`, daño `1,5 × 1,18^T`, XP `1,5 + 0,2T` y oro `1,5 + 0,15T`. El techo `maxItemLevel = 70 + 3T` es un nivel entero (73–130). |
| `itemBudget(iLvl)`, nivel de objeto 1–130 | Factores adimensionales `offense` y `health`. Hasta 70: bases 1,065 y 1,05. Desde 71: bases 1,075 y 1,055. Cada base se eleva a `iLvl−70`. Ambas ramas valen 1 al evaluarlas en la frontera de 70; el primer paso avanzado da 1,075 y 1,055. El presupuesto escala un valor de objeto. El cálculo de poder efectivo del personaje corresponde a otra etapa. |
| `paragonBonus(category, n)`, puntos asignados desde 0 | Fracción aditiva `Bmax × n/(n+100)`. Claves y asíntotas: `ofensiva` 0,30; `defensiva` 0,25; `utilidad` 0,20; `dominio` 0,15. Por ejemplo, 100 puntos ofensivos aportan 0,15 (+15 %). El nivel del enemigo y el techo de iLvl se calculan exclusivamente con sus propias entradas de nivel y dificultad. |
| `xpUnit(L)`, 1–70 | Unidad de XP `X(L) = 10 × 1,04^(L−1)`. |
| `minutesPerLevel(L)` y `levelXp(L)`, 1–69 | Duración del ascenso L→L+1 en minutos y umbral entero `round(24 × X(L) × minutos)`, a una tasa de referencia de 24 unidades X(L) por minuto. El nivel 70 ya alcanzó el máximo de campaña. |
| `paragonXp(P)`, rango actual desde 0 | XP entera requerida para P→P+1: `round(240 × X(70) × (1+P/100)^0,65)`. P indica rango y n indica puntos invertidos en una categoría. |

### Duración y precisión

| Nivel antes de subir | Ascensos | Minutos por ascenso | Minutos del tramo |
|---|---:|---:|---:|
| 1–9 | 9 | 7 | 63 |
| 10–19 | 10 | 9,9 | 99 |
| 20–34 | 15 | 11,4 | 171 |
| 35–49 | 15 | 13,8 | 207 |
| 50–59 | 10 | 16,2 | 162 |
| 60–69 | 10 | 19,8 | 198 |
| **Total** | **69** | | **900** |

- Las potencias usan el operador JS `**`. Los valores continuos se devuelven con precisión binaria de `Number`. Solo se aplica `Math.round` al final de cada umbral de XP (mitades positivas hacia arriba). Sumando para cada nivel su XP redondeada dividida por su tasa se obtienen **899,9952827766 minutos**. Son unos 0,28 segundos menos que las 15 horas teóricas. En juego también cuentan desplazamientos, pausas y rendimiento real por encuentro.
- Todos los índices y contadores exigen `Number.isSafeInteger` dentro de su dominio. Las entradas fuera de dominio, fracciones, texto, NaN, infinitos y categorías desconocidas lanzan `RangeError`. Para P y n se admite de 0 a `Number.MAX_SAFE_INTEGER` (9 007 199 254 740 991); esa frontera protege la representación exacta del contador. Para valores mayores haría falta otro contrato numérico.
- Cerca de la asíntota se usa la identidad `1 − 100/(n+100)` para evaluar la fracción. En contadores muy altos dos asignaciones sucesivas pueden devolver el mismo bono representable; también puede repetirse un umbral entero de XP por redondeo. En el mayor rango admitido el coste de un ascenso es 42 266 375 198 714 XP, todavía entero seguro. La acumulación de XP a lo largo de toda una partida queda fuera de esta API.

## Loot 2.0 — decisión registrada para una iteración posterior

- Máximo final de tres engarces por pieza compatible. Armas, cascos, anillos y amuletos aparecen con cero o un engarce natural; las corazas, con cero a tres. Las probabilidades concretas quedan abiertas.
- El Joyero o consumibles especiales permitirán añadir engarces hasta el máximo. La operación conservará la pieza y sus afijos. El coste aumentará según la cantidad de engarces existentes.
- Límites propuestos de gemas legendarias: una por pieza y tres activas por personaje. Validar costes y potencia mediante el laboratorio antes de su implementación.

## Reproducción

Desde la raíz, con Node.js v24.22.3:

```sh
node --test --test-isolation=none tests/balance-v2/core.test.mjs
```

Las [ocho pruebas](../tests/balance-v2/core.test.mjs) cubren extremos y razones sucesivas, las 24 dificultades, el cambio de base, las cuatro asíntotas y ganancias marginales, independencia de las referencias, las seis bandas y el tiempo acumulado, contadores seguros y rechazo de entradas. La evaluación del ritmo de combate y de la economía requiere los futuros recorridos y simulaciones de ARPG-007.

## Laboratorio de encuentros

### Contratos de 007B

- **Ataque.** Las cantidades y factores son números finitos no negativos. `raw=(weapon+flat) × coefficient × (1+additive+0,0025 × mainStat) × special`. El llamador pasa en `special` el producto de los multiplicadores especiales (neutro 1). Crítico = bruto × (1 + extra). Esperanza = bruto × (1 + probabilidad × extra). DPS de la habilidad = esperanza × impactos/s. Porcentajes expresados como fracciones. La API rechaza probabilidades críticas superiores a 0,60, extra superior a 2 y frecuencia superior a 3/s. Corresponde a una habilidad que impacta con esa cadencia durante todo el intervalo.
- **Defensa.** Para un impacto positivo, separar los puntos físicos y elementales. Para cada parte usar su índice y K = 100 × 1,04^(nivel−1). Reducir por índice/(índice+K), con máximo 0,60 para armadura y 0,50 para resistencia. Sumar ambas partes y multiplicar por (1−reducción general), hasta 25 %. El resultado es el golpe conectado ordinario. Esquiva (hasta 25 %) anula el impacto. Condicional a conectar, bloqueo (hasta 30 %) absorbe el 30 % del golpe. Por último el escudo disponible absorbe hasta su saldo. La pérdida de vida por rama es max(0, daño de esa rama−escudo). La API expresa el daño que llega a vida antes de limitarlo por muerte.
- **Esperanza y vida efectiva.** Ponderar las pérdidas de las tres ramas por sus probabilidades. La vida efectiva frente a una secuencia de la misma mezcla es (vida+escudo inicial) / fracción media de daño que llega antes del escudo. El escudo se cuenta una sola vez. Este indicador continuo omite el exceso de daño del último golpe, curación, recarga y variación del número de impactos hasta morir. `expectedLoss` corresponde a un impacto con el saldo de escudo indicado.
- **Enemigos.** La instantánea congelada recibe nivel de encuentro 1–70, índice de dificultad y arquetipo. Vida = DPS de referencia × factor de vida × multiplicador de vida. Golpe estándar = vida de referencia × factor de daño × multiplicador de daño. Los factores y las unidades de XP son los siguientes.

| Arquetipo | Factor vida (s de DPS base) | Factor daño | Unidades XP |
|---|---:|---:|---:|
| Frágil | 0,8 | 0,03 | 0,6 |
| Normal | 2,2 | 0,06 | 1 |
| Resistente | 5 | 0,10 | 2 |
| Élite | 12 | 0,12 | 4 |
| Minijefe | 30 | 0,15 | 10 |
| Jefe | 60 | 0,18 | 20 |
| Jefe de acto | 100 | 0,20 | 40 |

- **XP.** La instantánea fija X(nivel enemigo) × unidades × multiplicador de dificultad. Multiplicar al final por max(0, 1−max(0, min(nivel jugador,70)−nivel enemigo−3)/12) y por el factor de premio (1 por defecto, 1,25 para +25 %). Paragon queda fuera de ambas operaciones. Conservar fracciones durante la simulación. Para una futura transferencia entera, sumar los premios con el residuo anterior, transferir la parte entera inferior una vez y conservar la fracción. Esta versión sólo calcula premios. El redondeo a diez cifras significativas pertenece a la presentación TSV.

### Ejecución reproducible

Desde la raíz con Node v24.22.3, ejecutar:

```sh
node --test --test-isolation=none tests/balance-v2/core.test.mjs tests/balance-v2/encounters.test.mjs
node tools/balance-v2/lab.mjs encuentros > encuentros.tsv
node tools/balance-v2/lab.mjs comparacion > comparacion.tsv
```

Las 16 pruebas pasaron. Se repitieron ambas salidas CLI y coincidieron los SHA-256. Encuentros produjo `898ed3433ba2ef720722d588ceaf99e6f9e56f58565fdd5f8358832ae2b60f11` y comparación produjo `095efc534529db97347d427633f29f60bfa25eecfc0c79e14d116767ba19424f`.

### Lectura de los informes

La matriz cruza niveles 1, 10, 20, 35, 50, 60 y 70, las 24 dificultades, siete arquetipos y builds de 75 %, 100 %, 125 % y 200 %. En el perfil de referencia el iLvl es 70. Los perfiles de equipo usan el techo de la dificultad, techo menos cuatro y, en Tormento, el techo anterior (Maestro para TI). En las básicas el perfil máximo ya sirve como referencia. Son ensayos controlados del techo incluso a niveles bajos. La potencia real de objetos de campaña queda por modelar.

Como hipótesis de sensibilidad, DPS = referencia del nivel × potencia de build × presupuesto ofensivo. Vida = referencia de vida × presupuesto de vida. Así se puede variar un solo factor. Cada fila supone un enemigo aislado, DPS continuo, golpe enemigo físico, armadura K, bloqueo 30 %, esquiva 25 %, sin escudo ni reducción general. El tiempo de eliminación en segundos es vida enemiga/DPS. La última columna estima minutos de combate continuo hasta el siguiente ascenso desde cero XP al repetir el encuentro al mismo nivel, con premio fraccional y sin pausas. A nivel 70 se usa el primer umbral de Paragon. La tasa excluye viaje, recursos, tiempos muertos, grupos y derrotas.

| Nivel 70, equipo máximo | Build | Normal (s) | Élite (s) | Jefe (s) |
|---|---:|---:|---:|---:|
| Normal | 100 % | 2,20 | 12,00 | 60,00 |
| Maestro | 100 % | 4,84 | 26,40 | 132,00 |
| Maestro | 200 % | 2,42 | 13,20 | 66,00 |
| TXX | 100 % | 5,48 | 29,87 | 149,37 |
| TXX | 200 % | 2,74 | 14,94 | 74,69 |

En Maestro, iLvl 70 aporta presupuesto 1 y la vida enemiga crece ×2,2. Para entrar simultáneamente en las tres bandas de la tabla se requiere al menos 4,84/3 ≈ 1,614 veces el DPS de referencia. El escenario 125 % aún tarda 3,872 s contra el normal. Frente al normal de Maestro, el golpe esperado sobre vida es 115,70, la vida efectiva es 11 039,07 y el premio es 224,59 XP. Con build al 100 %, el primer ascenso de Paragon requeriría 12,91 minutos de ese combate idealizado.

En las 17 248 filas hubo 8 155 tiempos superiores, 35 inferiores y 1 666 dentro de banda. Las 7 392 restantes corresponden a frágiles, resistentes y minijefes sin objetivo temporal definido. El informe aplica 1–3 s al normal, 8–20 s al élite y 45–120 s tanto al jefe como al jefe de acto, extremos incluidos. Estos recuentos ponderan cada escenario por igual, incluyendo los perfiles coincidentes y el control de iLvl 70 en Tormentos altos. No representan la frecuencia de encuentros en una campaña.

### Procedencia de la comparación v1

La comparación de 24 filas reproduce exclusivamente factores escalares de [main.js en 9224c8f](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/9224c8f/js/main.js). Líneas 5, 48–50 y 1477 para dificultad, curva de XP y última base de vida. Líneas 1261–1262 para el factor plano del objeto. En TXX la vida de dificultad pasa de ×2 973 908,55 en v1 a ×190,82 en v2, el daño de ×994,66 a ×41,09 y la XP de ×251 a ×5,5. El factor plano de pieza v1 (×3325,26) y el presupuesto ofensivo máximo v2 (×76,65) operan sobre magnitudes distintas. Quedan fuera los redondeos por afijo, compresión, builds, rachas, IA y rotaciones. Una comparación de DPS observado requiere una traza de acciones con duración real. [Auditoría](TECHNICAL_AUDIT.md)

## ARPG-007C — Poder de un personaje equipado

### Entradas y orden

El evaluador acepta una instantánea con clase, nivel, cuatro atributos innatos opcionales, piezas físicas, pasivas, Paragon asignado y modificadores explícitos. Cada contribución en `breakdown` tiene ID único, estadística, valor, categoría y fuente. El resultado incluye las sumas `raw`, los valores limitados `effective` y las magnitudes de combate `derived`. Se puede reconstruir, por ejemplo, armadura sumando el aporte de cada afijo y la conversión de Fuerza. Para explicar la mitigación física se aplica la fórmula de 007B a esa armadura y al nivel.

1. Partir de 10 + L − 1 por atributo secundario y 15 + 2(L − 1) por principal. Guerrero y Paladín usan Fuerza, Cazador, Asesino y Monje usan Destreza, Arcanista y Nigromante usan Inteligencia. Una instantánea explícita reemplaza los cuatro valores innatos.
2. Añadir vida base candidata 90 + 4(L − 1). A nivel 1, con 10 de Vitalidad, resulta en los 130 de referencia. El crecimiento lineal deja visible la contribución del equipo a niveles altos. Partir de un ataque/s, 5 % de probabilidad crítica y 50 % de daño crítico adicional.
3. Verificar ranura, ID, afijos y gasto de cada pieza. Sumar una vez su base de arma y sus compras. Incorporar pasivas, otras fuentes y Paragon por separado. Asignación provisional de los bonos de 007A: ofensiva a daño aditivo, defensiva a reducción general, utilidad a reducción de coste y dominio a reducción de enfriamiento. Los fixtures aíslan el equipo dejando estos puntos a cero.
4. Convertir atributos totales una vez. Fuerza aporta 1 armadura, Destreza 1 índice de esquiva, Inteligencia 0,5 resistencia, Vitalidad 4 vida y el principal 0,0025 daño aditivo por punto. Convertir índice de esquiva R a R/(R+4K), sumar esquiva directa y limitar. La constante candidata 4K sitúa R=K en 20 %, por debajo del tope ordinario. K(L) tiene ahora su propia función con la misma curva de 007B.
5. Limitar críticos (60 % y 200 %), ataques/s (3), mitigación física (60 %) y elemental (50 %), reducción general (25 %), bloqueo (30 %), esquiva (25 %), enfriamiento (40 %) y coste (35 %). La velocidad comprada es aditiva en ataques/s. Para una habilidad, el coeficiente es por impacto y los impactos/s son ataques/s efectivos × impactos por ataque. Cuatro impactos completos a tres ataques/s producen doce impactos/s. El argumento histórico de 007B conserva el comportamiento para un impacto por ataque.
6. Evaluar ataque y defensa con las funciones de 007B. El informe usa una habilidad de un impacto con coeficiente 1 y el golpe físico estándar de cada enemigo. La vida efectiva y la pérdida esperada corresponden a esa mezcla de daño. El informe también muestra la mitigación elemental por separado.

### Presupuestos candidatos

Un punto normalizado compra las unidades indicadas. El coste por unidad es su recíproco. La tabla aplica a las siete ranuras del conjunto normal de equipo (`js/main.js`, líneas 12 y 166). Las asignaciones de prueba por ranura se muestran en la segunda tabla. Mano secundaria y reliquias especiales quedan para una iteración posterior.

| Afijo | Unidades por punto | Escala |
|---|---:|---|
| Fuerza, Destreza, Inteligencia | 0,5 | Fija |
| Vitalidad | 0,5 | Presupuesto de vida |
| Vida directa, armadura | 2 | Presupuesto de vida |
| Resistencia | 1 | Presupuesto de vida |
| Daño aditivo, ataques/s | 0,002 | Fija |
| Probabilidad crítica, bloqueo, reducción de enfriamiento o de coste | 0,001 | Fija |
| Daño crítico adicional | 0,004 | Fija |
| Reducción general | 0,0005 | Fija |

| Ranura | Puntos comunes | Destino ofensivo | Destino defensivo |
|---|---:|---|---|
| Arma | 100 | Daño aditivo | Vitalidad |
| Casco | 70 | Principal | Resistencia |
| Pecho | 100 | Principal | Armadura |
| Guantes | 70 | Ataques/s | Armadura |
| Botas | 60 | Principal | Vida |
| Anillo | 60 | Probabilidad crítica | Vitalidad |
| Amuleto | 80 | Daño crítico adicional | Resistencia |

La capacidad se multiplica por 1 / 1,08 / 1,20 / 1,30 / 1,40 para común, poco común, épico, legendario y mítico respectivamente. Ancestral y primordial se reservan como calidades superiores. A un ataque/s, el daño medio base del arma es 0,20 × DPS de referencia(70) × presupuesto ofensivo(iLvl). Crece con el iLvl incluso manteniendo exactamente las mismas compras. La Vitalidad comprada escala con presupuesto de vida y luego se convierte a vida por cuatro. Ningún segundo factor de presupuesto se aplica al total.

### Fixtures e informe reproducible

Siete clases × ocho etapas × tres perfiles = 168 instantáneas. Inicial equipa sólo arma. Campaña usa nivel e iLvl 35 en Difícil, básico 70 usa Experto, Maestro equipa siete legendarios iLvl 70 y los Tormentos V/X/XV/XX usan iLvl 85/100/115/130. En cada ranura se dedica 85 %, 15 % o 50 % a la compra ofensiva según el perfil ofensivo, defensivo o equilibrado. El resto va al afijo defensivo. Se pueden exportar los presupuestos, puntos, valores, IDs y fuentes de las 168 configuraciones como JSON.

```sh
node --test --test-isolation=none tests/balance-v2/*.test.mjs
node tools/balance-v2/equipped-lab.mjs > equipamiento.tsv
node tools/balance-v2/equipped-lab.mjs fixtures > fixtures.json
```

**Resultados en Node v24.22.3.** Los 672 encuentros emparejados con la etapa y los 588 de estrés excedieron el máximo temporal de su banda. El estrés enfrenta cada conjunto anterior a TXX con enemigos TXX del mismo nivel. La etiqueta progresión expresa el emparejamiento previsto, sin estimar la probabilidad de obtener las piezas. Cada fila incluye la mejora aislada por +1 iLvl de arma, con idénticos afijos, puntos y resto de equipo. Para iLvl 130 se compara 129→130. Estas comparaciones son contrafactuales, incluso si el siguiente iLvl excede el techo de la etapa.

| Guerrero ofensivo, enemigo normal | DPS | Vida | Vida efectiva física | Pérdida esperada por impacto | Segundos de eliminación |
|---|---:|---:|---:|---:|---:|
| Maestro | 752,19 | 767,80 | 957,89 | 271,76 | 9,92 |
| TV | 2 225,64 | 873,55 | 1 138,12 | 595,33 | 10,24 |
| TX | 6 585,39 | 1 109,62 | 1 582,68 | 1 244,09 | 10,56 |
| TXV | 20 250,83 | 1 710,09 | 2 987,39 | 2 323,83 | 10,48 |
| TXX | 59 919,74 | 2 977,19 | 7 173,50 | 3 854,46 | 10,81 |

En Maestro el guerrero ofensivo tarda 54,13 s ante un élite (banda 8–20) y 270,64 s ante un jefe (45–120). El normal de Maestro exige unos 2 488 DPS para caer en tres segundos. Ninguna de estas configuraciones alcanza esa potencia. Un arma 70→71 en la comparación aislada añadiría 56,41 DPS al guerrero ofensivo. En TX y TXX el daño esperado por impacto ya supera la vida de ese perfil. La pérdida esperada es el daño entrante antes de truncar por muerte. Los tiempos de eliminación suponen que el personaje sigue atacando y no estiman la probabilidad de victoria.

El catálogo usa la misma ancla y el mismo ataque para todas las clases. Las diferencias de atributo principal afectan defensas y las asignaciones simétricas producen DPS iguales entre clases en un mismo perfil. Queda pendiente medir habilidades reales, movilidad, recursos, cadencia enemiga, combinaciones alternativas de afijos y tiempo sobre el objetivo antes de revisar las curvas.

Verificación de entrega sobre `59f2482`: pasaron las 24 pruebas (8 de cada fase). Dos ejecuciones del informe TSV de equipamiento dieron SHA-256 `8d6d90b72930b594134ce3adf4c040cb22b63c944001831764171644c824f71e`. El TSV histórico de 17 248 encuentros reprodujo su hash de 007B tras separar la constante de mitigación.

## ARPG-007C2 — Calibración candidata

El [informe 007C2](ARPG-007C2.md) define el evaluador calibrado, las asignaciones Paragon corregidas, los presupuestos base, las rotaciones sintéticas y los resultados. Se preserva la referencia 007C; no se adopta todavía el balance en el motor.

## ARPG-007D — Generación de Loot 2.0

[LOOT_V2_SPEC.md](LOOT_V2_SPEC.md) documenta el generador candidato, contexto, rarezas, calidad, iLvl, Smart Loot, afijos, engarces naturales y calibración de objetos generados. Se conserva el evaluador 007C2 y no se conecta al motor.

## ARPG-007E — Presupuesto de gemas

[ARPG-007E.md](ARPG-007E.md) documenta el taller aislado, aportaciones de gemas mediante fuentes separadas y 2520 escenarios pareados. No cambia las curvas ni los evaluadores previos. Los efectos legendarios condicionales son escenarios de laboratorio, no eventos reales.

## ARPG-007H — Calibración integral (aislada)

[Auditoría integrada](ARPG-007H.md) de 294 builds optimizadas locales, 56 sinergias dirigidas y 70 configuraciones de campaña. `audit.mjs` propone ancla 0,55 a nivel 70 (control 0,50), mejor ajuste agregado y de comprobación, sin alterar EHP; empeora algunas configuraciones ofensivas. Se conserva 0,50 antes del 70 y el candidato histórico G3 sigue vigente. No es balance activo del motor; revisar combate real, cadencia y autoridad antes de integrar.
