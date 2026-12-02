# ARPG-007G1 — Poderes legendarios y objetos únicos (candidato)

Base main `b755a9a6394f258b8067f974b2f727c8257d784a`, PR #12 integrado. Rama `feat/arpg-007g1-unique-powers`. Entrega aislada en Balance 2.0/Loot 2.0 y loot-lab. No altera el juego original, arranque, guardados, módulos históricos ni curvas. Sets y Cubo reservados para próximas entregas. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 abierta.

## Identidad y generación

El nuevo módulo powers.mjs define el catálogo versionado 2.0-007G1.1. Un único es una identidad especial con un poder derivado de una pieza válida de rareza base legendaria o mítica (incluidas calidades ancestral y primordial). No es una rareza adicional ni cambia el número o presupuesto de afijos, nivel, APS, familia base, calidad o engarces. No todos los legendarios son únicos en esta entrega. La asignación es candidata: 35% condicional entre elegibles; selección uniforme entre definiciones universales de la ranura y definiciones de la clase de origen compatibles con la base. Las tasas de rareza, nivel y Smart Loot de 007D permanecen intactas.

uniqueFor verifica el objeto mediante verifyLoot y deriva identidad, tirada y valor mediante un flujo FNV-1a/Mulberry32 separado, con dominio [powerVersion, itemId, seed]. No se almacenan valores de poder duplicados ni se aceptan cantidades de la interfaz. El catálogo debe conservar su versión para reconstruir la identidad en futuras migraciones. verifyUnique coteja metadatos externos con la derivación canónica. La misma semilla e identidad de recompensa producen el mismo resultado; reutilizar identidades entre dificultades correlaciona las muestras y no representa premios independientes. Las piezas de origen y el historial artesanal siguen intactos. Esta es validación reproducible, no protección criptográfica ni autoridad persistente.

Tirada de poder r: ordinaria [0,70;0,90), ancestral [0,90;1), primordial 1. Valor = máximo del catálogo × r. Calidad no añade un multiplicador universal y no modifica presupuesto. El poder no se vuelve a tirar mediante encantamiento ni reforja 007F; las estrellas y los engarces tampoco lo modifican. Se mantiene la clase de origen de la pieza. El poder de clase queda inactivo en otra clase, aunque la pieza base pueda equiparse; se conservan las restricciones de nivel y armas del evaluador 007D.

## Catálogo inicial

Los máximos son incrementos de las estadísticas indicadas, no multiplicadores directos de DPS. Reducción y enfriamiento en puntos porcentuales. Los nombres son identidades de diseño sobre familias existentes, no nuevas bases 3D ni ranuras.

| ID | Nombre | Ranura | Clase | Estadística máxima | Condición | Puntos |
|---|---|---|---|---|---|---:|
| umbral | Filo del Umbral | arma | universal | 8% skillDamage | singleTarget | 30 |
| vigilia | Yelmo de la Vigilia | casco | universal | 6% healthPct | siempre | 30 |
| bastion | Coraza del Bastión | pecho | universal | 2 pp reduction | guard | 30 |
| reloj | Guantes del Reloj Roto | guantes | universal | 3 pp cooldown | siempre | 30 |
| sendero | Botas del Sendero Velado | botas | universal | 6% additive | afterDodge | 30 |
| resonancia | Anillo de Resonancia | anillo | universal | 10% resourceGeneration | lowResource | 30 |
| eclipse | Amuleto del Eclipse | amuleto | universal | 7% skillDamage | area | 30 |
| juramento | Juramento de Hierro | arma | guerrero | 10% skillDamage | area | 40 |
| muralla | Muralla de Cenizas | pecho | guerrero | 8% healthPct | guard | 30 |
| lucero | Lucero Errante | arma | cazador | 10% skillDamage | singleTarget | 40 |
| rastro | Rastro de la Luna | botas | cazador | 8% additive | afterDodge | 30 |
| constelacion | Constelación Fracturada | arma | arcanista | 10% skillDamage | alternating | 40 |
| oraculo | Sello del Oráculo | anillo | arcanista | 10% resourceGeneration | lowResource | 30 |
| aurora | Voto de la Aurora | arma | paladín | 10% skillDamage | guard | 40 |
| alba | Manto del Alba | pecho | paladín | 8% healthPct | guard | 30 |
| velo | Velo del Ocaso | arma | asesino | 10% skillDamage | afterDodge | 40 |
| silencio | Sortija del Silencio | anillo | asesino | 8% additive | singleTarget | 30 |
| cenotafio | Cenotafio de Cristal | arma | nigromante | 10% skillDamage | summon | 40 |
| eco | Corona del Eco | casco | nigromante | 10% resourceGeneration | summon | 30 |
| loto | Loto de Obsidiana | arma | monje | 10% skillDamage | alternating | 40 |
| serenidad | Manos de Serenidad | guantes | monje | 4 pp resourceCost | lowResource | 30 |

## Presupuesto y condiciones

resolvePowers ordena las piezas por prioridad fija arma, casco, pecho, guantes, botas, anillo, amuleto; reserva hasta 100 puntos por personaje. Cada compatible reserva su coste si entra, incluso cuando la condición está inactiva; los incompatibles no reservan. Los que no entran quedan visibles pero inactivos. Máximo tres poderes a la vez; no se impide equipar siete únicos ni se pierden sus afijos. La prioridad fija es candidata, no se implementa aún selección manual de prioridades. Los costes no son oro, ni se consumen al activar. No confundir el presupuesto con límite global de DPS.

Las condiciones admitidas son afterDodge, area, summon, alternating, guard, singleTarget y lowResource. Se validan booleanos explícitos; por defecto false. Las primeras cuatro también se pasan al sistema de gemas; las tres nuevas no llegan al validador 007E. Los efectos se aplican como aportes de estadística en todo el escenario simulado, no al evento real correspondiente. La prueba con todos true es sensibilidad superior hipotética (puede combinar condiciones que no coincidan en el juego). En particular area/singleTarget no son filtros reales de objetivos, guard no crea una habilidad y lowResource no consulta la reserva de la rotación. No hay eventos, procs, invocaciones reales, nuevas habilidades ni cambios de comportamiento de combate en esta entrega.

evaluatePoweredCharacter compone evaluateEconomicCharacter, manteniendo contribuciones de gema y estrella, materialización artesanal, compatibilidad y límites. Cada poder activo añade una sola contribución category poder con ID por pieza; se rechazan aportes externos que declaren esa categoría o prefijo. No modifica el DPS base del arma, iLvl ni presupuesto de afijos. No pretende bloquear todos los modificadores manipulados del cliente (aún falta autoridad). Sets y Cubo no participan en los 100 puntos actuales; su presupuesto conjunto deberá diseñarse antes de conectarlos.

## Laboratorio visual

Generar botín y fabricar piezas usan las mismas funciones previas y los metadatos derivados se muestran automáticamente si corresponden. Inventario: nombre único, etiqueta y filtro, manteniendo colores de rareza. Inspector: familia base, clase, tirada, efecto, condición y coste. Personaje: puntos reservados y estado activo/condición/otra clase/sin presupuesto. Comparador: estadísticas y cambio de reserva/estado de poderes de la configuración propuesta. La forja y el joyero operan sobre los mismos objetos.

Catálogo de muestra: permite elegir una de nueve definiciones (siete universales y dos de clase) y buscar el primer ejemplar compatible de esa identidad mediante findUnique. Sólo nivel 70 y Maestro o superior, hasta 8192 tiradas, sin gasto de la billetera ficticia; conserva la rareza y calidad generadas, añade sólo la pieza encontrada, consume los ordinales recorridos y no cambia el estado si falla. Esta búsqueda es una herramienta explícita de prueba, no una receta, probabilidad de drop por encuentro ni sistema de adquisición jugable. No se guardan las sesiones.

## Evidencia ejecutada

Snapshot temporal Linux, Node 22.16.0. Se cotejaron los 27 archivos de módulos, herramientas, pruebas e interfaz con sus hashes de GitHub antes de editar. Regresión inicial 66/66; final 73/73 (7 nuevas), sin fallos finales ni omitidas. Primera prueba de frecuencia falló por reutilizar la identidad de premio y semilla entre dificultades; se corrigió el diseño de muestra con IDs independientes por dificultad sin cambiar la probabilidad del generador. Se verificaron los 21 únicos dirigidos, 7200 objetos en matriz 24×300, 100 controles de nivel 19, integridad de origen/JSON, tiradas, presupuesto, prioridad independiente de orden de equipo, clase incompatible, efectos booleanos, duplicados, composición de gemas/estrellas/poder, comparación sin mutación y reforja. No se afirma una auditoría exhaustiva de todas las sinergias optimizadas.

Informe de frecuencias (10.000 objetos por dificultad, Guerrero nivel 70, semilla 20261202, identidades diferentes). Elegibles = legendario y mítico incluidas calidades avanzadas. Ancestral/primordial son subconjuntos de únicos.

| Dificultad | Elegibles | Únicos | % de elegibles | Ancestrales únicos | Primordiales únicos |
|---|---:|---:|---:|---:|---:|
| Maestro | 779 | 277 | 35,56 | 0 | 0 |
| TV | 1517 | 498 | 32,83 | 56 | 6 |
| TX | 2507 | 880 | 35,10 | 112 | 9 |
| TXX | 3533 | 1225 | 34,67 | 207 | 6 |

Informe pareado: 420 configuraciones de equipo idénticas a 007D (10 por clase/dificultad, primera pieza compatible por ranura). Control sin poderes reproduce DPS y vida de 007D dentro de tolerancia. Comparación con condiciones falsas y todas verdaderas: 1260 evaluaciones. Sin gemas ni estrellas en esta matriz; composición se prueba aparte. No representa búsqueda optimizada ni combate real.

| Dificultad | Con algún único /70 | Mediana normal sin poder (s) | Mediana condiciones activas (s) | Ganancia media DPS | Máxima observada DPS |
|---|---:|---:|---:|---:|---:|
| Maestro | 10 | 3,37 | 3,37 | 0,44% | 5,54% |
| TI | 18 | 3,57 | 3,54 | 0,51% | 5,70% |
| TV | 21 | 3,59 | 3,58 | 0,62% | 5,15% |
| TX | 42 | 3,45 | 3,39 | 1,89% | 9,66% |
| TXV | 37 | 3,58 | 3,50 | 1,69% | 8,88% |
| TXX | 40 | 3,80 | 3,71 | 1,21% | 7,44% |

Todas las configuraciones respetan el límite de 100 puntos y tres activos. Las medianas con condiciones falsas coinciden con el control a precisión de tabla; no implica ausencia de aportes defensivos. Los incrementos modestos son esperables por frecuencia, tipo de poder y estadística aditiva. No se ajustaron curvas para alcanzar objetivos. Se necesita medir builds elegidas, gemas/estrellas completas, eventos reales, supervivencia y efectos conjuntos con sets y Cubo.

Chromium 144.0.7559.96: tres recorridos offline aprobados (1440×900, 390×844, 320×720). Incluye regresión de gemas y forja, catálogo de nueve opciones, muestra Juramento de Hierro, tirada, comparación, equipamiento, condición área que cambia estado de inactivo a activo, condición guardia, filtro único, cambio de nivel y controles de errores JS y ancho. No se probó HTTP Live Server ni hardware físico. El harness usa los mismos módulos con rutas adaptadas mediante import map.

Reproducción desde raíz:

```sh
node --test tests/balance-v2/*.test.mjs
node --check loot-lab/app.mjs
node tools/balance-v2/powers-lab.mjs frequencies
node tools/balance-v2/powers-lab.mjs summary
python tools/balance-v2/visual-smoke.py
```

Último comando opcional, requiere Playwright Python y Chromium ya instalados. Informes repetidos byte a byte, SHA-256 summary 27cff6421659d52306675ed3d8e8aed8f1cc1d2ac8925cdca412f9fcdc6c371a; frequencies 38738fa7d7abffef0edd95890707e520b773dd8be799507dee7690efa5c772e2. Los siete archivos de código/interfaz/pruebas publicados se cotejan con los blobs ejecutados. Próximo: sets (007G2 candidato), después Cubo, presupuesto conjunto y calibración antes de integrar. No se cierra ARPG-007 ni se desbloquea 002.
