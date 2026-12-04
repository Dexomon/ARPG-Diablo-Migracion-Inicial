# GODOT-008B-WORLD-CORE — Mapa lógico y viaje

Autor: Programador B. Tarea preautorizada en PROGRAMADOR_B.md al terminar
GODOT-006C (PR #46). Base exacta:
`86a7ca470520cd556ec062e4a940d2f66eae0a64`, rama
`feat/godot-006c-activity-core`. Rama de esta entrega:
`feat/godot-008b-world-core`. PR separado, sin merge.

## Alcance y trazabilidad

Se porta un primer lote fijo de 40 zonas terrestres y las 86 puertas
dirigidas (43 enlaces recíprocos); no el mapa físico del navegador.
El contrato de la interfaz está en [WORLD_API](../contracts/WORLD_API.md).

| Fuente (en la base) | Migrado en esta entrega | Excluido / pendiente |
|---|---|---|
| js/main.js: ACTS (265), BIO (406), ZK y zinfo (519–521), extensión ZK (593) | 5 nombres de actos, 7 clases de zona, Refugio, IDs y nombres de zinfo | Colores, rosters, obstáculos, biomas físicos y medidas legacy |
| loadZone (522–550) | town ↔ fN, campos sucesivos, fN ↔ c/h/l/r, cN ↔ mN, hN ↔ sN, town ↔ iN; IDs de puerta/retorno | Colisión, spawn, coordenadas, distancia, interacciones, obstáculos, población y recompensas |
| INT y wrapper zi2 (1547–1554) | 4 interiores con sus nombres y etiqueta de servicio | NPC, altares, comerciante, gremio, herrería, mobiliario, sus paneles |
| travel (556), mapP (558), wrappers (1205–1225) | Visita por puerta y servicio lógico de viaje; registro por perfil | Teleport UI/debug, fog, punto de viaje físico S.wp, trampas y bloqueo por combate |
| d0/d9 en loadZone, wrappers en torno a 1205–1224 | Nada; no son nodos fijos de este grafo | Mazmorra sin fin, pisos, palancas, jefes por piso y salida; consultar 006A/006C para actividades, sin equiparar sus IDs |
| río/puentes, riverGen y lz29 (1687) | Nada | Obstáculos, paso de ríos y auditoría física de caminos |
| v42, seaLayout/startSea/startIsle (2136–2193) | Nada | mar, w0 y otros destinos dinámicos, islas procedurales, rutas de barco, misiones de mar |
| docs/world/00-index.md, 01-decisiones.md, GUIA-AGENTES.md, 01H-campana.md | Se respeta distinción entre inventario técnico y biblia; sin modificar nombres o historias | Progresión de campaña, desbloqueos narrativos, relaciones entre regiones, decisiones de canon |
| docs/world/03-atlas-mundial.md §5, 03-geografia-candidata.md, catalogos/05-mapa-regiones-ciudades.md | Conservar IDs técnicos/labels del prototipo | Correspondencias propuestas con Lúvara/Neral/Umbral, fortaleza, DIM-001; no asignar REG ni declarar canon definitivo |

Variantes: loadZone usa rótulos de portal «Acto N», «Guarida del jefe»,
«Ruinas antiguas», «Mina profunda», «Tienda», «Gremio», «Templo»; los nombres
de zona provienen de zinfo/INT, no de esos rótulos. Se mantiene «Guarida»,
«Ruinas», «Mina», «Tienda del Mercader», «Gremio de Aventureros»,
«Templo de la Aurora». ACTS y BIO concuerdan en los cinco nombres.
El sufijo de acto es 0–4 aunque la presentación sea 1–5. actIndex=-1
para town e interiores; hotelería y demás servicios no se inventan.

## Decisiones provisionales

- Grafo fijo de datos puros, versionado; listas ordenadas por familia y
  destinos lexicográficos. No RNG ni escenas. BFS verifica alcanzabilidad
  y reciprocidad implica retorno. La suite contrasta con un grafo separado
  enumerado desde el legado, incluidos los 1600 pares posibles (no sólo
  los válidos) y BFS desde las 40 zonas.
- Los cinco campos tienen acceso directo desde town (legado). No se propone
  un orden obligatorio de actos ni bloqueo por nivel.
- safe=true para town/interiores es sólo metadata. El viaje lógico por
  waypoint no equivale al punto de viaje físico S.wp del navegador:
  admite destino hub o field descubierto y origen seguro o field,
  no descubre zonas ni permite escape desde mazmorra u otras zonas peligrosas.
  Es una política provisional aprobada en la tarea. A debe decidir contacto,
  desbloqueo físico y cuándo una transición es segura (incluido combate).
- Cada perfil empieza en town. Una cotización no tiene efectos.
  Commit exige cotización canónica, origen/revisión actual y recibo nuevo.
  La identidad de perfil y los eventos vienen de A. Las pruebas no
  convierten recibos en autoridad anti-cheat ni siquiera si la estructura
  externa es válida. No se verifica historia física.
- 4096 recibos por estado, no purge: una vez lleno se bloquean nuevos
  viajes; A y B deberán acordar migración si se alcanza. Separar recibos
  por identidad de perfil en persistencia (ambos IDs admiten /;
  no usar receiptId sin perfil como identidad global).
- Restore sólo en instancia nueva; exige versión, identidad, tipos,
  límites, zonas y recibos únicos, orden estructural del descubrimiento,
  coherencia entre revisión, viajes, zona inicial/actual. A guarda y
  restaura el snapshot; sin guardar archivos directamente, sin emitir XP,
  oro, materiales, botín, contrato, misiones, llaves ni piedras.

## Pruebas ejecutadas

Entorno Linux, Godot `4.7.2.stable.official.ed1daf0bf`, headless,
desde copia temporal limpia de la base exacta + los scripts de B y luego
una copia con balance/loot del núcleo 002E congelado en
`fe413008f29d69f64fd4de74dca5d09ed27146ec`. XDG_DATA_HOME,
XDG_CONFIG_HOME y XDG_CACHE_HOME aislados. Importación headless del
editor exit 0, sin errores/advertencias en los logs. Se copiaron únicamente
los tres UID nuevos de esa importación. No se tocó el ensamblador.

Desde raíz del repo (P=godot-prototype):

```sh
godot --headless --path "$P" --editor --import --quit
godot --headless --path "$P" --fixed-fps 60 --script tests/world_core/world_smoke.gd
godot --headless --path "$P" --fixed-fps 60 --script tests/dungeons/dungeon_smoke.gd
godot --headless --path "$P" --fixed-fps 60 --script tests/activities/activity_smoke.gd
for t in smoke inventory_smoke abilities_smoke quest_smoke progression_smoke loot_odds_smoke; do
  godot --headless --path "$P" --fixed-fps 60 --script "tests/$t.gd" -- --demo --no-save
done

# En otra copia temporal del proyecto, agregar sólo balance y loot
# extraídos de 002E fe413008f29d69f64fd4de74dca5d09ed27146ec.
# P apunta a esa copia.
godot --headless --path "$P" --fixed-fps 60 --script tests/world_core/world_smoke.gd -- --with-core
godot --headless --path "$P" --fixed-fps 60 --script tests/dungeons/dungeon_smoke.gd -- --require-balance
godot --headless --path "$P" --fixed-fps 60 --script tests/activities/activity_smoke.gd -- --require-core
git diff --cached --check
```

| Suite | Aprobadas/total | Alcance |
|---|---:|---|
| world_smoke | 39044/39044 | 40 zonas, 86 puertas, 1600 pares, 100 recorridos/8000 pasos |
| dungeon_smoke | 6465/6465 | 1236 layouts |
| activity_smoke | 27109/27109 | 1554 catálogos de ofertas |
| smoke | 21/21 | demo |
| inventory_smoke | 30/30 | demo |
| abilities_smoke | 24/24 | demo |
| quest_smoke | 14/14 | demo |
| progression_smoke | 31/31 | demo |
| loot_odds_smoke | 497/497 | demo/paridad |
| world_smoke (002E presente) | 39044/39044 | mismo núcleo independiente; --with-core es etiqueta, no activa integraciones |
| dungeon_smoke (002E) | 6910/6910 | Balance obligatorio |
| activity_smoke (002E) | 27985/27985 | 876 comprobaciones adicionales de core |

Todas las ejecuciones de la tabla finalizaron con código 0, cero fallos.
Checksum SHA-256 del catálogo con JSON.stringify(original, "", true, true):
`c463ee7109408e111212f4b828dcbdbfc667bd3640b172d252b444fd34b033be`.
El test fija esa huella y comprueba RNG global intacto. Simulaciones con
RNG local, comprobación de recibos/revisiones/descubrimiento en cada paso,
replay en cada paso y roundtrip JSON cada veinte pasos; cap 4096,
restauración con IDs incorrectos, tipos y arrays adulterados (incluye ciclo),
cotizaciones incompletas/obsoletas/repetidas, vías permitidas y no
permitidas, copias mutables sin efectos en originales.

Durante desarrollo se corrigió un fixture de prueba de ciclo que intentaba
insertar un Array en Array[String], y una errata al transcribir la huella;
la versión final se ejecutó íntegra en las copias temporales.

No se probó visualmente ni en Windows, ni contacto físico con puertas, ni
integración acumulativa 006B/006D/008A. No se afirma que las 40 zonas tengan
geometría construida; eso queda a cargo de A. No se testearon mar, campaña,
persistencia física ni recompensas nuevas; están fuera de alcance.

## Exclusividad de archivos

- scripts/world_core/world_catalog.gd (+ .gd.uid)
- scripts/world_core/world_travel.gd (+ .gd.uid)
- tests/world_core/world_smoke.gd (+ .gd.uid)
- contracts/WORLD_API.md
- docs/GODOT-008B-WORLD-CORE.md

Todas las rutas relativas a godot-prototype. Sin modificar otras rutas.
Consultar PR y rama de coordinación para el SHA final y la revisión.
008C/009B son cola futura, no activadas por esta entrega.
