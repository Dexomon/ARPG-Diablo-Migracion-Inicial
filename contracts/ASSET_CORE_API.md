# ASSET_CORE_API — GODOT-014B, v1

`preload("res://scripts/asset_core/asset_catalog.gd")` (RefCounted, consultas estáticas puras, no nodos/preload de modelos). A conserva instancias, animación, colisión, montaje y recompensas.

| Método | Devuelve |
|---|---|
| creature_asset(creature_id: String) -> Dictionary | Asset + creatureId:String; {} si ID no existe en CreatureCatalog |
| list_creature_assets() -> Array[Dictionary] | 79 entradas en orden CreatureCatalog |
| class_asset(cls: String) -> Dictionary | Asset + classId:String; siete IDs exactos de ClassCatalog (paladín acentuado), {} otros |
| model_asset(model_key: String) -> Dictionary | Asset sin ID de especie, 15 modelos originales incluso Tharun; {} desconocido |

Asset: modelKey:String (clave de exportación o placeholder), resourcePath:String (res://assets/edran_creatures/<modelKey>.gltf), available:bool, scale:float, forwardYaw:float (radianes), clips:Dictionary con idle/walk/attack/defeat:String. Para fallback: path "", scale 1.0, yaw 0.0, clips {}. No existen clips simulados; los cuatro están verificados en todos los recursos disponibles. Cada retorno y sus hijos son copias independientes. Sensible a mayúsculas; no usar IDs como rutas. No cargar rutas aportadas por usuario.

available indica exportación e importación comprobada en paquete de esta tarea, no que el ensamblador vigente ya lo incluya. Consumidor comprueba ResourceLoader.exists, PackedScene y AnimationPlayer bajo su propia autoridad, degrada a placeholder si falta recurso. Aplicar scale/yaw exclusivamente al hijo visual: fuentes +X forward, +Y up, metros (1/16 m por unidad fuente); yaw +PI/2 hace coincidir -Z convencional de Godot. No multiplicar tamaño collider ni recalcular daño. Modelo v2 de clase es diseño original provisional, con equipo por defecto integrado, no sustituye el Guerrero v3 ni implica personalización final. No usar el modelo de un Tharun como prueba de hostilidad.

No se cambia CreatureCatalog.modelKey: usar este catálogo para resolver la ruta de presentación nueva y los aliases anteriores sólo en su propio contrato.
