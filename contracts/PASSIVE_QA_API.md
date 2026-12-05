# 007B · Contrato de auditoría del piloto

Precargar `res://scripts/passive_qa/effect_audit.gd`. Dos funciones estáticas, sin estado de personaje, premios ni dependencias de escena. La referencia interna es el snapshot del piloto congelado #56. Se memoiza para la auditoría repetida en el hilo principal.

| Firma | Entrada y salida |
|---|---|
| audit_node(node: Dictionary) → Dictionary | Recibe un nodo de snapshot(). Devuelve nodeId:String, status:String, reason:String, sources:Array[Dictionary]. |
| audit_atlas(snapshot: Dictionary) → Dictionary | Recibe la instantánea completa nodes/edges/regions/roots. Devuelve las mismas claves con nodeId vacío y añade nodes:Array de informes en orden canónico. |

Un nodo canónico obtiene unmapped y reason no_effect_rule (free_root para raíz). Una entrada desconocida o alterada obtiene invalid y unknown_or_changed. Un catálogo incompleto, reordenado o distinto obtiene invalid, snapshot_mismatch y nodes vacío. La comparación admite números JSON integrales por valor exacto, conserva orden de listas y distingue números de booleanos. Un grafo personalizado puede ser topológicamente válido y ajeno al catálogo auditado.

Ejemplo: audit_node sobre el nodo canónico hierro-1 devuelve `{"nodeId":"hierro-1","status":"unmapped","reason":"no_effect_rule","sources":[]}`. Añadirle una clave value hace que se devuelva invalid. Cada llamada entrega datos propios. El estado supported se reserva para una futura regla demostrada y versionada capaz de producir id/category/source/stat/value. Ninguna entrada actual cumple ese requisito. La auditoría es opcional y no se invoca desde Stats.
