# COLLECTION_VIEW_API — GODOT-026B
`scripts/collection_view/collection.gd`: CanvasLayer modular (layer 21,
PROCESS_MODE_ALWAYS), panel:PanelContainer público. Códice original con
categorías, progreso, búsqueda, filtros Todos/Descubiertos/Sin descubrir,
lista y ficha con modelo. A controla teclas y exclusión de overlays.
No pausa árbol ni altera inputs globales. Cerrar por botón/Esc.

- `configure(provider:Callable)->void`: provider sin argumentos, debe retornar
  snapshot confiable derivado de COLLECTION_API. Refresca, puede antes de _ready.
- `toggle()->bool`: abre (refresca y enfoca Cerrar) o cierra (libera preview),
  devuelve visibilidad. `refresh()->void`: actualiza sin mutar datos, limpia
  detalle y selección anterior; llamada reentrante ignorada.
- `panel`: consultar visible; hijos no son interfaz estable.
- Snapshot exacto CollectionState v1 o su proyección sin receipts:
  {version:"edran-collection-1",characterId:String,revision:int,counts:Dictionary,
  unlocked:Array[String],receipts?:Array}. Receipts no se leen ni copian, sólo
  se comprueba tipo y cantidad = revision si se incluye; el proveedor debe
  pasar resultado de State.validate con su ledger autorizado, nunca UI/archivo
  arbitrario. Esta vista no autentica ni reconstruye recibos.
- characterId ASCII seguro 1..80; revision int 0..4096; counts hasta 160 claves
  de catálogo/agregados COLLECTION_API, int 1..1000000 (visita/página/acto
  individuales=1). unlocked hasta 153 IDs de catálogo sin duplicados, cada
  no-inicial respaldado por count>=threshold. No se infieren unlocks omitidos.
  Datos parciales pueden ser subconjunto confiable de counts/unlocked; campos
  estructurales ausentes, tipo, ID o umbral inválidos => todas ocultas, mensaje no
  disponible. No afirmar completitud de datos parciales.
- Lista total 153, tipos all/bestiary/discovery/campaign/page/title/achievement
  con 153/79/40/5/15/6/8 entradas. Progreso = unlocks explícitos/total de tipo.
  Todas las entradas no descubiertas tienen el mismo texto neutro; no datos de
  descripción, ID, target, umbral, imagen/modelo o búsqueda por nombre secreto.
  Una consulta de búsqueda no vacía sólo coincide con nombre/descripción de
  entradas descubiertas. Puede mostrar totales de categoría, no identidades.
- En ficha descubierta, nombre y descripción de Catalog; count histórico si
  no initial; no fórmulas de stats/bonus. En bestiary, usa AssetCatalog exacto y
  ResourceLoader.exists; modelo PackedScene original de assets/edran_creatures/
  en SubViewport con World3D independiente, cámara ortogonal y luz local.
  Carga a demanda un modelo estático, libera al cambiar/filtrar/cerrar.
  Si falta modelo/import, etiqueta explícita de arte no disponible; no asigna
  otro monstruo. Sin preview para otras colecciones o datos ocultos.
- `model_preview.gd` interno: clear(), show_creature(id), has_model().
  Sólo collection.gd llama show_creature después de comprobar unlocked;
  este helper visual no tiene autoridad y no debe exponerse a entradas libres.

No concede descubrimientos, títulos, recompensas, logros, equipamiento, XP,
oro ni altera ledger. El proveedor A entrega estado del perfil activo y llama
refresh o reconfigure inmediatamente al cambiar sesión/perfil, sin retener
datos de otro personaje. No integración a arena ni instalador en esta tarea.
