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
