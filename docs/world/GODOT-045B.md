# GODOT-045B — Plan de expansión sucesiva, 33 regiones
Padre exacto #129 ed3509019fb12cf6ae37b9a066cb53eb8561fc19. Base de
contenido piloto #117 congelada. Plan de consolidación 07/12/2026: A
integra el piloto town/f0/c0, D no implementa mapas. No se modifican
EXPANDED_MAP_API, v1, escenas ni generación v2. Todas estas fichas
son propuestas, no geometría lista para jugar ni canon geográfico nuevo.

## Orden de construcción (sujeto a QA del piloto)
1. Acto I, r0 ruinas y h0 casa desde f0; m0 mina desde c0; s0 sótano
   desde h0; l0 guarida desde f0. La progresión técnica del itinerario
   y el único jefe tienen prioridad sobre dimensión. Probar retorno
   y objetivo de campaña antes de extender al siguiente acto.
2. Acto II f1 desde f0, c1 y r1/h1 desde f1, m1 desde c1, s1 desde h1,
   l1 al final. Replicar patrones que pasen QA, no copiar distribución
   de bosque. Usar bioma y orientación propios.
3. Actos III–V repetir ese orden de enlaces canónicos; validar cada
   banda de nivel y sus jefes antes de abrir otro lote.
[Índice completo de las 33 regiones](expansion_next/INDEX.md) con nombres,
llegadas, prioridades, ratios y hitos. Cada fila del JSON aporta el grafo
dirigido con retorno exacto, sites/secret, landmarks, asentamiento
candidato, diseño original contextual, actividades elegibles y métricas
de referencia de 4 mapas v1. Las prioridades no son gating del viaje.
No se añade ningún enlace físico; town conserva selector de A.

## Diseño cuantificado
| Tipo | Ratio suelo útil v2/v1 candidato | Features nuevas | Base útil v1 m² (muestra) | Objetivo útil m² (muestra) | Mín. marcadores / 10000m² |
|---|---:|---:|---:|---:|---:|
| Campos | 1.9–2.2 | 6–14 | 140292–194724 | 266571–428328 | 0.490 |
| Cuevas | 1.8–2.2 | 5–10 | 17640–28296 | 31752–62244 | 2.249 |
| Casas | 1.7–2.1 | 4–8 | 11232–18756 | 19116–39384 | 3.301 |
| Ruinas | 1.8–2.2 | 5–10 | 16812–31932 | 30276–70236 | 1.993 |
| Minas | 1.7–2.2 | 4–9 | 17424–27180 | 29628–59796 | 2.174 |
| Sótanos | 1.6–2.0 | 3–7 | 9972–17352 | 15984–34704 | 3.458 |
| Guaridas | 1.3–1.7 | 3–6 | 18828–29412 | 24480–49968 | 2.402 |

Se usa escala existente 9/6m. Ratio sobre pisos útiles, no rectángulo;
min ceil y max floor sobre baseFloorCells. 132 muestras = 33×4 seeds
(0,42,713,uint32 máximo), nivel menor/diff 0 en semillas pares y nivel
mayor/diff 3 en impares. Cifras de v1 medidas, v2 objetivos por fórmula,
no generación ni garantía de encaje. Guaridas más compactas para no
diluir el encuentro del jefe. Densidad de diseño = (sites no secretos +
landmarks + features mínimas) / área máxima propuesta × 10000. Se
excluyen puertas, bajas y secretos para no inflar densidad; no implica
visibilidad simultánea, aparición o descubrimiento. Fixture incluye
también densidad de bases por área máxima (campos mínimo observado
0.669/10000m²); preservar población tarda más en recorrer, por eso
repartir bases no jefes entre núcleo y expansión (35–55% en área nueva,
si espacio y escena lo permiten) y concentrar encuentros próximos a
puntos de interés sin tapar el camino. No duplicar enemigos ni loot.
Si la prueba de paseo revela demasiado espacio vacío, reducir el tamaño
o enriquecer orientación/propósitos antes de pedir cambios de economía.

## Identidad y patrones
Ver [diagramas por acto](expansion_next/INDEX.md) y
[7 patrones internos](expansion_next/route-patterns.svg).
Raíces/resina, arcilla/arenisca, escarcha/pedernal, dovelas/escritura,
basalto/escoria distinguen biomas sin crear pueblos o geografía canónica.
Los 33 explorationBeat son propuestas de composición originales basadas
en los nombres de LandmarkCatalog (no nuevo ID). Enclaves y barrios son
restos/candidatos, nunca zona segura, comercio ni NPC activo. Secretos
ocultos hasta evidencia de A, sin coordenadas en plan. Evitar marcadores
en UI visibles por defecto y arte duplicado. Reusar módulos de kit,
landmarks y regional activities según autoridad, no introducir actor
nuevo para rellenar cada claro.

## Puertas de aceptación futuras (TODAS pendientes de implementación)
- Selección de la próxima zona sólo después de tránsito real del piloto
  y aprobación A/Dexo. Límite heredado de piloto 128×64/8192 celdas como
  objetivo conservador, no prueba de espacio; si no cabe no recortar
  identidad ni saltar cap sin revisión del contrato por A.
- Dos caminos cardinales internos con extremos comunes e interiores
  disjuntos donde sea natural; en guarida deben reunirse ANTES del jefe.
  Corredor válido para actor y offsets de wings; no puentes transitables
  ficticios, ni puertas adicionales. Mantener todos los retornos y
  sitios originales. BFS total desde llegada y acceso a cada POI.
- Meta blanda BFS al marcador visible más cercano <=18 celdas campo/16
  secundario, cap 24 heredado del piloto; no confundir con tiempo de
  combate ni visibilidad de cámara. Medir distribución real y distancias
  a entrada/retorno, reserva Manhattan >=4 spawns vs llegada/gate, >=3
  POI vs marcadores. Mantener encuadre, obstáculos legibles y rutas
  libres. Excluir secretos del mapa público.
- Preservar IDs y composición, arquetipos, nivel/seed, jefe único y
  reservas élites v1. Selección de oferta 044B toma autoridad v1 y
  disponibilidad según actores proyectados reales, no deducida de
  catálogos. No emitir XP/recompensas ni activar nuevos requisitos.
- Validar 4 dificultades y muestras amplias de seeds como 042B, viaje
  de ida/vuelta real, pausa/reentrada/derrotas/recibos, cámara y colisiones.
  Medir CPU/memoria/nodos, GPU/Windows y recorrido humano. El equilibrio de
  duración, densidad y escala sólo se acepta jugando. No activar nuevos
  mapas normales ni modificar piloto antes de QA.

## QA y reproducción
Linux Godot 4.7.2 headless, copia aislada, sin perfil real. Suite
2346/2346, 33 regiones, 132 mapas v1 generados, 280 sites (33 secretos),
74 landmarks y 65 gates dirigidos del subconjunto con retorno canónico.
Pruebas de todos IDs, prioridad, llegada, reciprocidad, niveles, bounds,
densidad, población/jefe, rutas conceptuales, historia distinta, copia
de catálogos, regeneración exacta de cinco JSON. No es validación BFS
de v2 todavía inexistente. Import exit 0. Python stdlib: 33 filas/6 SVG
XML válidos, seis exportaciones Inkscape PNG exit 0 (revisión visual de
Acto I y patrones; los PNG no se commitean). No screenshots de gameplay.
```sh
godot --headless --path godot-prototype --script tests/map_expansion_plan/expansion_plan_smoke.gd -- "$(pwd)/godot-prototype/docs/world/expansion_next"
godot --headless --path godot-prototype --script tests/map_expansion_plan/expansion_plan_smoke.gd
python3 godot-prototype/tests/map_expansion_plan/draw_plans.py
```
La regeneración de docs sólo es herramienta QA independiente; no añade
contrato ni autoridad runtime. Entrega a A para revisión después de
piloto; no merge ni release.
