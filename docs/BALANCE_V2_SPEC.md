# ARPG-007A — Núcleo matemático candidato

Revisión del 2026-12-02. El [núcleo](../js/balance-v2/core.mjs) exporta funciones puras para el laboratorio de [Balance 2.0](BALANCE_V2.md). El archivo `.mjs` permite usar importaciones explícitas en Node sin configurar un gestor de paquetes ni cambiar el tipo de los scripts clásicos. Sus únicas entradas son los argumentos; los objetos de salida pertenecen al llamador.

## Decisiones de diseño

La campaña tiene regiones fijas, nivel máximo 70 y un objetivo de 12 a 18 horas, con hordas rápidas y jefes tácticos. En endgame se prevén versiones avanzadas de las regiones, cuatro dificultades básicas más veinte Tormentos, Paragon sin tope de diseño y con rendimiento decreciente. El objetivo es botín moderado, mejoras permanentes limitadas mediante Renacer y un modo Aventura inspirado en Diablo III. Las tasas reales de botín, los tiempos de combate y las mejoras de Renacer requieren diseño y medición posteriores.

## Contrato de las curvas

| Función y dominio inclusivo | Salida y unidades |
|---|---|
| `referencePower(L)`, nivel 1–70 | `dps = 20 × 1,065^(L−1)` en puntos de daño por segundo; `health = 130 × 1,05^(L−1)` en puntos de vida. Referencias para calibración. |
| `difficulty(index)`, índice 0–23 | De 0 a 3: Normal, Difícil, Experto, Maestro. Ternas de multiplicadores `(health, damage, xp)`: (1; 1; 1), (1,35; 1,15; 1,15), (1,70; 1,30; 1,30), (2,20; 1,50; 1,50). Los campos de oro e iLvl básico quedan pendientes de especificación y se omiten. |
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
