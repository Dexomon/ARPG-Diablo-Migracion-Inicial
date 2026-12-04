# GODOT-023B — EXPLORATION-LIFESTYLE-CORE

Programador B. Base exacta: GODOT-022B (PR #73),
`b3f3b6e53a47bf192440c14ab55e46262938af13`. PR independiente apilado,
para revisión de A; no merge ni instalador. Sólo archivos de exploration_core
y este contrato/documento.

## Inventario de la fuente

Referencia: `js/main.js` del mismo árbol; números de línea orientativos,
los símbolos son la referencia estable. No se ejecutaron callbacks JS de juego.

| Área | Fuente | Migración y límites |
|---|---|---|
| Viaje | travel (556), WPT (1205–1216), mapP | El mapa de navegador incluye d0 y puntos en f/c/r/m/l/h/s; activa al acercarse a menos de 40 unidades. WORLD_API gobierna los 40 IDs terrestres y 86 puertas, más restrictivo que legacy. Sólo waypoint a hub/campo descubierto y activado por A. |
| Montura | 99 Montura (1228–1230), C.mnt, daño y movimiento | Nivel 20, G, +60% velocidad, imposibilidad de atacar y desmontaje por daño. Consulta de elegibilidad, sin efectos. |
| Barco | seaBuild, loadZone, ca42, st44 (2132–2203) | Muelle de town a w0, destinos de muelle w1..w6, +60% velocidad y no acumulación con montura. Exclusivamente descripción. |
| Archipiélago | ISN, SQT, seaLayout, seaMission, isleBuild | 10 nombres candidatos, hasta 6 islas en 800 intentos, mar 5200x3800 e isla 2800x2000 en unidades históricas. Misiones de isla: 15 enemigos, cofre, 3 rescates, bestia; mar: carta, 10 criaturas, 3 islas, 300 s contrabando. No algoritmo geográfico nuevo: sort aleatorio legacy no es portátil y ZID de isla usa bioma, no ID del muelle. |
| Pesca | FISH, fishStart, ACT.fishpull, NPCM.pescador (1995–2007) | Seis especies/pesos, espera 1200–3400 ms, ventana 1300 ms. Pescador en town; sin nivel mínimo en fuente. No simulación, captura, RNG, inventario, logro ni premio. |
| Cocina | FOOD, cook, ca37, st37 (2013–2019), NPCM.cocinero (1696) | Cinco recetas de peces; nombre, ingrediente, cantidad, duración 120/180 s y af exactos. Una comida de pez activa en legacy. Estofado, asado, té: servicios de compra 90 s, sin ingredientes explícitos; descripción, no recetas fabricadas. |
| Bendiciones | NPCM.sacerdote, npcBuy, price (1694–1699) | Menor gratuita, curación y reducción de daño 90 s; mayor pagada, EXP y oro 120 s. Datos históricos, no curación, precio ni buff. |

Las funciones de recompensa del legado (pesca, navegación y comida) no se
trasladan. Tampoco la fórmula de precio dinámico ni su equivalencia con
economía de Godot. Los IDs de servicios cocinero-*/sacerdote-* coinciden
con INTERIOR_API; Gremio i2 y Templo i3 conservan su ubicación de WORLD_API.

## Decisiones y seguridad

- Autoridad explícita de perfil activo, zona, revisión, nivel, vida, contacto y
  activación; las reglas de puerta/waypoint delegan en WorldTravel restaurado
  temporalmente, sin consumir recibo. El hub es implícito; no hay d0 ni mar.
- La montura usa la zona actual como destino y el estado mounted de A. Desmontar
  se permite incluso por debajo de nivel 20 si ya está montado; no es un
  desbloqueo de montura. No se inventan límites narrativos/de combate.
- Barco y archipiélago siempre se deniegan con descriptive_only; no se crean
  zonas, rutas, islas ni instancias falsas.
- Las recetas se consultan en i2/cocinero con contacto confirmado, actor vivo,
  perfil activo y stock explícito; sin requisito extra de nivel. Nombres de
  peces son las claves legacy exactas. Se rechaza stock no entero, negativo,
  desconocido o fuera del cap técnico de 1.000.000/unidad.
- Los efectos se conservan como datos Effect (id/v/t) sin convertir a fórmulas
  Godot. No existe API de consumo, premio, guardado ni aplicación. El contrato
  es deliberadamente de lectura; A decidirá escenas, transacciones y autoridad.

## Pruebas

Godot 4.7.2 headless en copia aislada del proyecto:
`godot --headless --path godot-prototype --script tests/exploration_core/exploration_smoke.gd`
→ 13642/13642 comprobaciones, 0 fallos. Se recorren las 40 zonas con WorldTravel;
40x40 combinaciones de puerta y 40x40 de waypoint; niveles 1..70; datos
adulterados, activación, contacto, perfil, revisión, estado, recetas, stock,
copias profundas y repetición de cotizaciones. La primera pasada detectó
una comparación de NaN consigo mismo en el test; se verificó su preservación
explícitamente y la segunda pasada dio verde. No se cambió una regla para
ocultar un fallo del producto.

`node godot-prototype/tests/exploration_core/source_oracle.mjs` → OK:
6 pesos, 5 recetas con efectos, 10 nombres de isla, tamaños, límites, tiempos,
nivel de montura y radio de waypoint comparados con literales JS. No se
ejecuta JS de gameplay. Importación headless del editor sin errores.

Sin QA de gameplay o visual: no se implementaron escenas ni autoridad final.

Regresión sobre el árbol acumulado de 020B–023B (misma copia importada):
| Batería Godot | Comprobaciones aprobadas |
|---|---:|
| world_presentation_core | 1385/1385 |
| collection_core | 653/653 |
| boss_core | 1542/1542 |
| exploration_core | 13642/13642 |
| interior_core | 2131/2131 |
| world_core | 39044/39044 |
| Total | 58397/58397 |

Los cuatro source_oracle.mjs pasaron. `node --test tests/models-v2/*.test.mjs
tests/gameplay-v2/*.test.mjs`: 30/30. Estas regresiones no sustituyen QA
de escenas.
