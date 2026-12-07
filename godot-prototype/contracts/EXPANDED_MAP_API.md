# EXPANDED_MAP_API — edran-expanded-map-2 (B: 040B–042B, D: 005D–007D)
Base de trabajo #112 `5d7ceffa0d651c327aae3e378e54d07dc209dec5`.
Contrato nuevo, no sustituye ni modifica REGION_API, WORLD_API, ENCOUNTER_CONTENT,
CAMPAIGN_ENCOUNTER_API, arquitectura de viaje, guardado, loot o combate.
Piloto: town (Refugio), f0 (Campos del Bosque Maldito), c0 (Cueva del Bosque
Maldito). Son el hub, primera zona exterior y primera zona secundaria de la
campaña técnica; no equivalen a toda la cartografía narrativa. Resto usa v1.

## API prevista en 041B
Preload `res://scripts/map_expansion_content/expanded_map.gd`, RefCounted puro.
- static generate(zone_id:String, seed:int, level:int, difficulty_index:int)->Dictionary.
  {} inválido o no soportado. Seed uint32, dificultad 0..3; town nivel 1..70
  (seguro, sin efecto poblacional), f0/c0 nivel 1..14 exacto de RegionCatalog.
- static from_region(layout:Dictionary)->Dictionary: acepta sólo f0/c0
  REGION_API v1 canónico; prepara proyección espacial v2 sin mutación.
- static validate(layout:Dictionary)->bool: comparación estricta con regeneración
  desde tupla de cabecera, tras comprobar tipos, tamaños y versión. No acepta
  floats JSON como int en Dictionary. No es autenticación.
- static authority_layout(layout:Dictionary)->Dictionary: sólo v2 regional válido;
  devuelve REGION_API v1 canónico original. town/invalid -> {}. Si ya se tiene
  autoridad congelada, from_region evita cambiar su tupla. No llamar validate o
  authority_layout cada frame; preparar al entrar, cachear por tupla/versión.
- static metrics(layout:Dictionary)->Dictionary: {} inválido; copia de métricas
  calculadas. No requiere recurso externo, nodos, reloj ni RNG global.
La cabecera siempre determinista por valor dentro de versión; nuevas proyecciones
no deben cambiar significado de un ID antiguo. Todo retorno es una copia nueva.
JSON de fixture es transporte de prueba: regenerar usando tupla de ints validados,
comparar equivalencia numérica sólo al leer JSON; nunca aceptar datos UI como
autoridad ni cargar una matriz arbitraria de un save.

## Layout, 23 claves exactas
Tipos JSON, salvo que la precisión tipada en memoria es estricta:
| Campo | Tipo / significado |
|---|---|
| version | String, edran-expanded-map-2 |
| zoneId | String town/f0/c0 |
| seed, level, difficultyIndex | int, dominios arriba |
| width, height | int 1..128, 1..64, producto <=8192 |
| tileSize | int metros por celda: town 3, f0 9, c0 6 |
| origin | {x:float,y:float,z:float}, esquina NW del suelo, y=0 |
| tiles | Array[Array[int]], height filas de width, 0 piso, 1 sólido, borde de muro |
| entrance | Point {x:int,y:int} |
| gates | Array[GatePoint], EXACTOS IDs/destinos y orden WORLD_API, todos únicos |
| spawns, props | Array[Spawn], Array[Prop], shapes REGION_API; identidades/cantidad/perfiles de v1, sólo proyección x/y puede cambiar. Town [] |
| paletteId | String forest |
| source | {version:String,width:int,height:int}; región edran-region-1/dimensiones v1, town edran-refuge-1/0/0 (no existe layout v1 de hub) |
| hubPlaces | Array[HubPlace], sólo town, otro [] |
| sites | Array[SitePlacement], sólo región, town [] |
| landmarks | Array[LandmarkPoint], sólo región, town [] |
| features | Array[Feature], puntos de interés originales descriptivos |
| districts | Array[District], regiones lógicas sin semántica de colisión |
| routes | Array[Route], rutas sugeridas, no todos los pisos |
| encounters | Array[Encounter], agrupación espacial de bases existentes |

Shapes:
- GatePoint {gateId:String,toZone:String,x:int,y:int}; gateId exacto de WorldCatalog.
- Spawn {id:String,x:int,y:int,archetype:String,level:int}; Prop {id:String,kind:String,x:int,y:int}.
  Listas en orden original; una proyección por ID, no nuevos spawns ni props v1.
- HubPlace {id:String,x:int,y:int}; IDs exactamente crypt, ruins, caverns, world,
  smith, cube, en ese orden. Reusar destinos/paneles existentes; i0..i3 son
  los GatePoint (identificar por toZone). training NO se ofrece en mundo normal:
  A lo mantiene admin (#113). No crear nueva actividad/función. En town,
  gate/town/f0..f4 son referencias/posiciones únicas de retorno en plaza norte;
  D mantiene **un selector world** para viaje exterior. No activar cinco
  transiciones directas ni saltar requisitos de nivel. Los interiores sí
  ejecutan su transición legítima. world es un punto independiente de gates.
- SitePlacement {siteId:String,x:int,y:int,sector:int}; ID exacto 028B, sector
  0..8 calculado sobre dimensiones v2 para agrupación descriptiva. No pasar
  v2 a SitePlanner v1. No exponer secretos antes de evidencia de A.
- LandmarkPoint {landmarkId:String,x:int,y:int}: ID exacto 032B, punto de
  orientación, no huella/obstáculo ni schema del planner v1. D selecciona
  escala visual no colisionante; no duplicar site art. Bridge, si presente,
  es vestigio, nunca autoriza gate ni cruzar tiles 1.
- Feature {id:String,name:String,kind:String,x:int,y:int}; nuevos IDs
  feature/{zoneId}/{slug}, kind plaza/settlement/overlook/worksite/rest/marker.
  Candidatos ambientales, sin NPC nuevo, comercio, recompensa, safe zone
  ni entrada funcional. Nombres originales provisionales. Son pocos y repartidos.
- District {id:String,name:String,kind:String,x:int,y:int,width:int,height:int};
  rectángulos descriptivos disjuntos, bounds válidos, no todos sus tiles son
  suelo. ID district/{zoneId}/{slug}; cobertura sobre pisos mediante distritos
  o corredores, no divisiones de autoridad.
- Route {id:String,kind:String,pairId:String,points:Array[Point]} orden cardinal,
  2..256 puntos distintos y contiguos, todos piso. kind primary/alternate/access/link.
  Par primary+alternate mismo pairId no vacío y mismos dos extremos, sin
  intersección interior (hay dos caminos realmente distintos). access/link
  pairId vacío. IDs route/{zoneId}/{slug}. No imponer movimiento automático,
  mostrar sólo lo explorado; no etiquetar secrets. No generar colisiones
  de decoraciones sobre estos ejes.
- Encounter {id:String,districtId:String,baseSpawnIds:Array[String]}; todos
  los spawns regionales exactamente una vez; grupos descriptivos por distrito,
  no nuevos IDs de actor, perfil, especie, jefe, loot, contador ni recibo.
  ID encounter/{zoneId}/{slug}. Town [], sin hostiles.

Caps: 9 gates, 48 spawns, 96 props, 6 hubPlaces, 16 sites, 4 landmarks,
16 features, 16 districts, 8 routes, 16 encounters y <=8192 celdas.
Tiles 1 nunca transitables; toda celda 0 alcanzable desde entrance por BFS.
Todas las posiciones interactivas/decoro puntual (entrance, gates, hubPlaces,
spawns, props, sites, landmarks, features) son únicas y piso interior.
Spawns a >=4 Manhattan de cualquier llegada/gate, >=2 entre sí, y no sobre
ruta sugerida del anexo; sites/landmarks/features separados del resto por
>=3 Manhattan cuando se colocan (excepto puntos hub y features de town:
>=2). No convertir decoración en colisión. Al dar volumen, D verifica
clearance de actor y alas (+/- .27 tile) y corredores; tile no define hitbox.
Base v1 conserva piso, puntos de entrada/gates/props y su proyección métrica:
origin=(-source.width*tileSize/2,0,-source.height*tileSize/2). Nueva ala al este,
dos accesos separados, seis áreas, anillo con atajos. Parte de bases hostiles se
redistribuyen por ID, no necesariamente conservan su pack espacial previo.
Town grid propio, origin=(-width*tileSize/2,0,-height*tileSize/2).
Centro de celda: Vector3(origin.x+(x+.5)*tileSize,origin.y,origin.z+(y+.5)*tileSize).
No recentrar región expandida usando width v2 (desplazaría posiciones v1).

## Autoridad, migración y D
1. Generar/conservar v1 exacto con seed/level/difficulty congelados (incluida
   reserva élite). Content.compose, Population.compose, overlay/binding y
   ledger se llaman EXCLUSIVAMENTE sobre v1. Para Population.compose, conservar
   baseId/offsetX/offsetZ y todos los campos de autoridad; D busca el spawn
   proyectado v2 por baseId y usa ese centro + offset métrico. No pasar un
   spawn v2 a Content.resolve. Si falta ID/compatibilidad, abortar preparación
   v2 y elegir fallback v1 ANTES de commit de viaje y creación de actores.
2. D usa tiles/gates/entrance v2 para colisiones, rutas/BFS, minimapa y posiciones
   reales. returnGateId exacto del grafo; verificar llegada en destino y realizar
   commit sólo cuando escena preparada. Sin atajo de permiso por routes/POI.
   Town world selector/servicios concretos los enlaza A/D; no inventar hooks.
3. Mantener IDs de actor y receipt de la visita. Persistencia de v1 intacta.
   Congelar versión espacial por expedición; no sustituir mapa en mitad de
   visita, ni mezclar niebla v1/v2 o reusar posiciones antiguas tras restaurar.
   Al migrar, iniciar nueva representación/fog de forma explícita por autoridad
   de A, conservar bajas y reservas válidas. Layout no se guarda aquí.
4. Para arte, usar v2 sites/landmarks/features directamente, no ejecutar planner
   v1 con tiles v2 ni montar encima otro set que duplique POI. Los IDs de
   037B/039B siguen iguales; sólo A valida inspección/descubrimiento y efecto.
   Si un sitio no tiene posición válida, no activar misión que lo requiera.
5. D puede partir de su fixture local, luego integrar #042B; selector de versión
   y fallback permanecen responsabilidad suya. B no modifica runtime ni escenas,
   no crea cuerpos o streaming. A #113 es referencia admin/menús.

## Métricas y aceptación
metrics: {baseAreaM2:int,walkableAreaM2:int,areaRatioPermille:int,floorCells:int,
annexFloorCells:int,annexSpawns:int,annexSites:int,maxFeatureDistanceCells:int,
routeCount:int,districtCount:int}. Ratio = floor(1000*walkable/base).
Región base área = count(v1 suelo)*tileSize²; town base nominal 50×50 m (2500 m²,
no medición libre de colliders). Distancia máxima BFS multi-fuente a
entrada/gates/hubPlaces/spawns/sites/landmarks/features, no cuenta props.
Objetivo medible: 1700..2400 permille de área útil aproximada (town referencia
nominal); 2 ramales independientes, 2 accesos en región, sitios y encuentros
en ambas mitades, máximo 24 celdas a un punto de interés. Si no se cumple,
informar rango real y no certificar. Meta no exige doblar enemigos/rewards:
densidad de combate baja si la misma población ocupa más suelo, compensar
con distribución y densidad de navegación/POI; revisión de balance sólo A.
Probar extremos, semilla/dificultad, tipos, copia, identidad, BFS, cobertura,
rutas, límites y no mutación, reproducibilidad y fixtures JSON por 042B.
