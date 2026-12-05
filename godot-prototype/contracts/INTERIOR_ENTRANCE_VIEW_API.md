# INTERIOR_ENTRANCE_VIEW_API — GODOT-031B

Visualización original, sin autoridad. Godot 4.x, preload por ruta; sin registrar autoload.

## `scripts/interior_entrance_view/catalog.gd` (RefCounted)
- `list_variants()->Array[Dictionary]`: 15 variantes independientes, copias. Cada una: id:String, kind:String (destino WorldCatalog), biome:String (vacío = fallback), motif:String, accent:String (hex RGB).
- `biome_for_gate(gate:Dictionary)->String`: valida gate canónico exacto WorldCatalog (id, from, to, returnGateId; cuatro String). Devuelve bioma de la región de origen; para origen seguro usa bioma de región destino; entre zonas seguras usa forest como paleta provisional. Inválido "".
- `get_variant(gate:Dictionary, biome:String)->Dictionary`: exige gate y bioma anterior; devuelve variante de tipo destino y override de bioma si existe; si inválido {}. Tipos cave, mine, house, basement, ruins, lair, field, hub, interior; 9 bases y 6 overrides (root-mouth, cinder-shaft, ice-mouth, winter-timber, bronze-remnants, obsidian-fangs).
- No genera ni modifica gates; no se inventan conexiones.

## `scripts/interior_entrance_view/view.gd` (Node3D)
- `build(gate:Dictionary,biome:String,tile_size:float,position:Vector3)->bool`: recibe gate canónico, bioma según catálogo, tile finito 0.5..16, posición finita local (longitud <=100000). Posición ES el centro indicado por A, no índices de celdas ni coordenadas calculadas. Devuelve false sin alterar contenido anterior si inválido. True reemplaza el contenido propio y comienza cerrado hasta recibir estado real. Los elementos ocupan los laterales, no sobre el centro: los bounds de las mallas están en una celda ±0.5 tile X/Z, hasta 0.37 tile en altura y dejan corredor |x| < 0.20 tile libre. Sin techo transversal ni suelo añadido. Etiqueta pequeña lateral; A decide orientación (rotar el nodo), altura y montaje.
- `set_available(allowed:bool,reason:String)->void`: A suministra resultado de acceso; true muestra accessible (verde, "Acceso disponible"); false + level_required, ámbar ("Nivel insuficiente"); false con cualquier otro motivo, cerrado (rojo, "Cerrado"). La razón se normaliza; no filtra ni representa detalles sobre llaves. Sin build es no-op. Es estado visual, no concede autorización.
- `inspection()->Dictionary`: {} antes de build o tras clear. Copia profunda con gateId:String (id exacto), variantId:String, biome:String, kind:String, position:Vector3, tileSize:float, allowed:bool, reason:String (accessible/level_required/closed).
- `clear()->void`: libera inmediatamente recursos/nodos propios; conserva hijos ajenos.
- No señales, input, viaje, colisión, bloqueo físico, triggers, NPC, loot, nivel, estado persistente, minimapa ni dependencias de A. El controlador debe comprobar el gate, nivel, proximidad y toda autorización independientemente; jamás usar inspection como autoridad.

## Conexión
A conserva su instancia por gateId, centra mediante layout validado, pasa biome_for_gate y tile_size; proyecta el resultado de permisos reales con set_available al actualizar zona/nivel/requisitos. Elimina instancias al descargar región. Las variantes y colores son provisionales, no implican cambios canónicos en mapa, narrativa ni contenido de destino.
