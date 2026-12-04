# WORLD_PRESENTATION_VIEW_API — GODOT-024B
`scripts/world_presentation_view/view.gd` extiende Node3D. Crear una instancia
por región, como hijo de un nodo de transformación identidad respecto del
sistema de coordenadas REGION_API de A. No modifica layout/escena externa.

- `build(layout:Dictionary,presentation:Dictionary)->bool`: acepta sólo Layout
  v1 canónico validado por RegionValidator. Presentation admite estas cinco
  claves opcionales (desconocidas o inválidas devuelven false, conserva vista previa):
  - style: Style exacto de BiomeStyle.get_style(layout.paletteId), opcional.
  - pois: Array[Dictionary] exacto y ordenado de PoiCatalog.list_for_zone(layout.zoneId),
    opcional. Ausentes ambos se consultan los catálogos. No inventa POI.
  - tileSize: int/float finito 0.5..16, default 2.0.
  - origin: Vector3 finito, longitud <=100000, default ZERO. Coordenadas
    locales al root: origin + Vector3((x+0.5)*tileSize,0,(y+0.5)*tileSize).
  - environment: bool, default false (no altera ambiente de A). Si true,
    instala WorldEnvironment propio; sólo usar en demo o escena sin otro.
- `clear()->void`: borra inmediatamente sólo nodo generado, recursos y
  reporte; repetible. `inspection()->Dictionary`: {} si vacío; copia profunda
  con zoneId:String, seed:int, paletteId:String, props:Array[Dictionary]
  {id,kind:String,x,y,variant:int}, pois:Array[Dictionary] {id,kind:String,x,y:int},
  batches:int,lights:int,environment:bool,style:Dictionary (WORLD_PRESENTATION_API).
- `static make_environment(biome:String)->Environment`: recurso nuevo con
  colores BIO, ambiente 0.65 y niebla ligera 0.0015; null si ID desconocido.
  A decide aplicarlo a su WorldEnvironment existente. No reset global.
- Mallas reutilizadas en MultiMesh por tipo; dimensiones de 020B acotadas
  uniformemente a 0.32 del tile, no alteran colisión. Props dentro del piso y
  distancia Manhattan >=3 de entrada, TODAS puertas y spawns del layout inicial.
  No se añaden collider, navegación, suelo o paredes adicionales sobre geometría
  real. A usa inspection().style.groundColor/wallColor en su material de terreno.
- Gate POI: aro plano (visual) centrado en celda real; no es trigger. Otros POI:
  antorcha de orientación en celda amplia libre escogida con RNG local y seed;
  omitir si no hay candidato. No es posición de NPC/jefe/cofre/evento ni interacción.
  Hasta 256 registros prop+POI (layout <=96 props más POI de catálogo), hasta 4 luces
  Omni sin sombras, mallas sin sombras. No audio ni recurso externo.
- No seguir actores en movimiento ni garantizar oclusión desde cualquier cámara;
  formas bajas, no opacas sobre gates/spawns iniciales, niebla suave y sin
  colisiones. A comprueba cámara, visibilidad y tamaño físico de personajes.
  No usar esta presentación como fuente de posiciones de gameplay.

Ejemplo: A crea región física y coloca View.new() como hijo del root.
Llama build(layout,{"tileSize":tamañoReal,"origin":origenReal}); si falla,
la región física sigue funcional. Al salir llama clear/free. No más de una
vista por región. Demo bajo tests/world_presentation_view/demo.tscn incluye
geometría y cámara sólo para inspección independiente.
