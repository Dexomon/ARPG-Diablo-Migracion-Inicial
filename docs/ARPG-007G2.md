# ARPG-007G2 — Sets de Loot 2.0 (candidato)

Base main `a7657fcf7ca027807c799431b3313eeb5a2849e9`, PR #13 integrado. Rama `feat/arpg-007g2-sets`. Entrega aislada en Balance/Loot 2.0 y loot-lab; no modifica motor, guardados, arranque, módulos previos ni curvas. Cubo reservado para 007G3.

## Identidad, obtención y compatibilidad

`sets.mjs` define el catálogo original versionado `2.0-007G2.1`. Cada identidad tiene seis posibles piezas (casco, pecho, guantes, botas, anillo, amuleto): 60 combinaciones de set/ranura, sin armas de set. Las bases, rareza, calidad, presupuesto de afijos, iLvl, engarces y procedencia siguen siendo 007D, y los únicos 007G1 conservan exactamente su derivación.

- Set elegible: origen con jugador y encuentro a nivel 70, Maestro o superior, slot admitido, rareza base legendaria o mítica y sin identidad única 007G1. Incluye ancestral/primordial si cumple los demás requisitos.
- Tirada candidata: 40% condicional entre esos elegibles; después 55% set de clase de origen, 15% cada universal. No significa 40% de todo el botín. La asignación no sustituye ni altera las probabilidades 007D.
- `setFor(original)` verifica el origen y usa flujo FNV-1a/Mulberry32 separado por [setVersion, itemId, seed]; devuelve metadatos congelados o null. `verifySet` coteja datos externos contra la derivación canónica. La identidad no se vuelve a tirar por artesanía. No hay doble identidad set/único, ni afijos adicionales gratuitos por pieza.
- La base no arma sigue siendo utilizable por otras clases si cumple el nivel requerido, pero las piezas de set específico ajeno no cuentan ni reservan puntos. Los universales funcionan en las siete clases. Se respeta el nivel requerido original del objeto (puede ser inferior a 70 en Maestro). El umbral cuenta únicamente ranuras distintas equipadas; inventario, duplicados y gemas no cuentan.
- Las piezas fabricadas 007F pueden derivar identidad con las mismas reglas (sin garantía de set). Estrellas, encantamiento, reforja, engarces y desmantelado conservan sus contratos; no escalan las bonificaciones del set. No se añaden recetas especiales.

## Catálogo y bonificaciones

Los incrementos son estadísticas del evaluador calibrado, no multiplicadores directos de DPS. pp = puntos porcentuales. Las condiciones se corresponden con los booleanos de 007G1; si no se indica condición, siempre activo al alcanzar umbral y tener presupuesto.

| Set (ID) | Clase | 2 piezas (15 pts) | 4 piezas (+20 pts) | 6 piezas (+25 pts) |
|---|---|---|---|---|
| Hermandad de la Fragua (fragua) | Guerrero | Vida +4% | Habilidad +7%, área | Habilidad +10%, guardia |
| Vigías del Horizonte (horizonte) | Cazador | Daño aditivo +3% | Habilidad +7%, objetivo único | Habilidad +10%, tras esquiva |
| Círculo del Prisma (prisma) | Arcanista | Generación de recurso +6% | Habilidad +7%, alternancia | Habilidad +10%, área |
| Custodios de Lucentia (lucentia) | Paladín | Vida +4% | Reducción +2,4 pp, guardia | Habilidad +10%, guardia |
| Pacto de la Penumbra (penumbra) | Asesino | Crítico +1,5 pp | Habilidad +7%, tras esquiva | Habilidad +10%, objetivo único |
| Custodios del Osario (osario) | Nigromante | Generación de recurso +6% | Habilidad +7%, invocación | Habilidad +10%, invocación |
| Senda del Equilibrio (equilibrio) | Monje | Coste de recurso −2,5 pp | Habilidad +7%, alternancia | Habilidad +10%, recurso bajo |
| Legado del Viajero (viajero) | Universal | Vida +4% | Reducción +2,2 pp, tras esquiva | Habilidad +8%, tras esquiva |
| Observatorio de los Astros (astros) | Universal | Enfriamiento −2 pp | Habilidad +6%, área | Habilidad +8%, alternancia |
| Juramento Gris (juramento-gris) | Universal | Daño aditivo +3% | Vida +6%, guardia | Habilidad +8%, objetivo único |

## Presupuesto conjunto y resolución

Se reutiliza `resolvePowers` sin cambiar 007G1: prioridad de únicos por ranura, coste 30–40. `resolveGearPowers` valida clase, nivel, objeto engarzado, IDs, ranuras y compatibilidad de base; cuenta sets y reserva del **mismo límite de 100 puntos**. Después de los únicos, los umbrales de sets compiten por orden 2, 4, 6 y, en empate, orden del catálogo. No se permite saltar un umbral anterior sin presupuesto. Si una condición es falsa, el umbral igualmente reserva; no consume puntos extra al activar. Estados: active, class, pieces, budget, condition. No se impide equipar la pieza base por falta de presupuesto. El coste es reserva de potencia, no moneda.

| Equipo | Únicos | Sets | Total | Resultado |
|---|---:|---:|---:|---|
| 6 piezas y arma única de clase | 40 | 60 | 100 | Tres umbrales disponibles, sujetos a condiciones |
| 4 piezas, arma única de clase y otro único | 70 | 15 | 85 | Umbral 2; umbral 4 bloqueado |
| 4 piezas, arma única de clase y dos únicos | 100 | 0 | 100 | Umbrales 2 y 4 bloqueados |
| 2+2+2 piezas, arma única de clase | 40 | 45 | 85 | Tres umbrales de 2 |

`evaluateSetCharacter` compone el evaluador económico 007F con modificadores únicos 007G1 y set de origen canónico (category set, id set/<id>/<umbral>). Rechaza aportes de poder o set inyectados por categoría o prefijo en pasivas/modificadores. Devuelve powers (diagnóstico 007G1), sets y gearBudget (spent, budget, setSpent, uniqueSpent). Las gemas y estrellas conservan presupuestos/sistemas separados. No cambia caps, DPS base de arma, ni valores de afijos. Para equipos sin sets, las estadísticas y resolución única coinciden con 007G1. No hay selección manual de prioridad por ahora; se conserva la política determinista G1.

Las siete condiciones se validan como booleanos. Son sensibilidades de escenario constantes, no eventos, habilidades, procs ni efectos reales de combate. Todas-true puede combinar estados que en un combate real no coincidirían. El límite de puntos no garantiza balance temporal ni autoridad contra manipulación arbitraria del cliente.

## Laboratorio visual

- Generación normal, fabricación y muestras de prueba muestran el set derivado con nombre de base + set, borde verde, etiqueta y filtro set separado de único; conserva rareza y calidad en el inspector.
- Catálogo: cuatro sets compatibles con cada clase aplicada (uno propio y tres universales), seis ranuras, costes y efectos. `findSetPiece` / `sampleSet` buscan hasta 8192 tiradas válidas, nivel 70 y Maestro o superior; añaden una pieza, consumen los ordinales recorridos, no gastan oro/materiales ni cambian estado si falla. Es un atajo de laboratorio, no receta o garantía de obtención real.
- Personaje: reserva única + set y total, progreso compatible x/6 por set, estados de cada umbral. Comparación pura de equipamiento: cambios de estadísticas, reserva, umbrales ganados/perdidos. Inspector: clase, identidad, efectos y condición; forja y joyero sobre el mismo objeto.
- Sin almacenamiento ni cambios en partida. Para usarlo en un navegador local, servir repositorio (no abrir file://) y navegar a loot-lab/index.html.

## Evidencia ejecutada

Snapshot temporal de archivos relevantes (todos cotejados por SHA de GitHub antes de editar; no es un clon completo), Node v24.22.3. Regresión inicial 73/73, final **81/81** (8 nuevas), cero fallos y omitidas. 60 combinaciones específicas de catálogo/ranura dirigidas; matriz de 16.800 objetos (24×700, siete clases) y 600 controles de nivel 19/45/69; determinismo, clase, rareza/calidad, exclusividad, falsificaciones, umbrales, duplicación de IDs y ranuras, prioridad, caps, combinación set/único/gema/estrella, comparación pura, taller y cambios de clase.

Frecuencias independientes: 40.000 objetos, 10.000 por dificultad, siete clases alternadas, semilla 20261202. Eligibles para set excluye arma y únicos de legendarios/míticos. Las calidades son subconjuntos de set.

| Dificultad | Elegibles set | Piezas set | % condicional | De clase | Ancestrales | Primordiales |
|---|---:|---:|---:|---:|---:|---:|
| Maestro | 411 | 142 | 34,55% | 78 | 0 | 0 |
| TV | 756 | 327 | 43,25% | 170 | 31 | 3 |
| TX | 1260 | 494 | 39,21% | 276 | 53 | 5 |
| TXX | 1723 | 678 | 39,35% | 360 | 136 | 12 |

Informe de sinergias: 126 builds dirigidas para siete clases en TX/TXX (56 completas, 56 con tres únicos y cuatro piezas, 14 con tres sets de dos piezas); 378 evaluaciones. Comparación de cada equipo idéntico con G1 todas-true, G2 condiciones falsas y G2 todas-true. Sin gemas/estrellas en esa matriz (composición probada aparte). No representa tiempo de obtención ni un óptimo global.

| Forma | Builds | Puntos | Umbrales activos / bloqueados (todas-true) | DPS medio adicional vs G1 | Máximo DPS adicional | Máximo EHP adicional |
|---|---:|---:|---:|---:|---:|---:|
| 6 + arma única | 56 | 100 | 168 / 0 | 7,41% | 11,81% | 6,56% |
| 4 + 3 únicos | 56 | 100 | 0 / 112 | 0% | 0% | 0% |
| 2+2+2 + arma única | 14 | 85 | 42 / 0 | 0,93% | 1,78% | 8,00% |

Todos respetaron el techo; incluso con condiciones falsas la reserva no cambia. En el caso de bloqueo total, las métricas todas-true coinciden con G1 exactamente. Límites candidatos de prueba: <35% ganancia DPS y <25% EHP incremental vs G1. No implican que cada build esté calibrada para las bandas de combate real. Las dos ejecuciones de cada informe coincidieron byte a byte: SHA-256 frequencies b0070e9880323151d2982850eaf6e385d2e30722d5052f49d1b740ff096b84e1; summary 43f80e3500f3774e89d36ba8ae2b3c450392e24e3285e39716f40164db858f76.

Sintaxis Node de módulos/herramientas/tests y js/boot.js, sintaxis Python del smoke y referencias HTML estáticas (71 IDs únicos, 53 referencias literales presentes), diff --check: correctos. Smoke ampliado para 1440×900, 390×844 y 320×720: **bloqueado, no aprobado**. El lanzador /usr/bin/chromium existe, pero falta el binario /usr/lib/chromium/chromium (ruta enlazada sin destino); navegador remoto no pudo conectar a localhost (ERR_CONNECTION_REFUSED). No se instalaron dependencias ni se intentó evadir restricciones. Se requiere ejecutar smoke en entorno con Chromium y Playwright instalados, y prueba Live Server/hardware físico.

Reproducción desde raíz:

```sh
node --test tests/balance-v2/*.test.mjs
node --check loot-lab/app.mjs
node tools/balance-v2/sets-lab.mjs frequencies
node tools/balance-v2/sets-lab.mjs summary
node tools/balance-v2/sets-lab.mjs builds
python tools/balance-v2/visual-smoke.py
```

Siguiente: ARPG-007G3 Cubo, sobre el mismo presupuesto; mantener derivaciones versionadas y preparar pruebas de sinergias completas/autoridad antes de integración. ARPG-007 sigue abierta; 001B pendiente y 002 bloqueada.
