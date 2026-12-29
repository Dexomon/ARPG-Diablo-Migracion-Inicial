# GODOT-126C · Alijo del Refugio

El consumidor común es `scripts/ui/stash_panel.gd`, creado por Arena y por HubServices. A conserva la autoridad sobre inventario, propiedad, talleres y perfiles. C añade exclusivamente presentación, consultas y QA.

## Presentación

`scripts/integration_c/c126_stash_tools.gd` extiende HFlowContainer. `filters_changed` solicita volver a proyectar las dos listas sin consultar el taller. `reset() -> void` limpia los filtros y emite una sola actualización. `normalized(value: String) -> String` conserva la ñ y normaliza mayúsculas, tildes y espacios de los extremos.

`project(rows: Array) -> Array` recibe filas verificadas por el panel. Cada fila contiene `item: Dictionary` del snapshot Loot 2.0, `marked: bool`, claves normalizadas `title` y `key`, más `label`, `info` e `icon` para la vista. Devuelve una lista nueva con referencias de lectura a las filas. Reutiliza FilterRules, ordena por nombre ascendente o rareza o iLvl descendentes y desempata por nombre e ID. El orden original respeta la autoridad. No combina objetos, no calcula precios ni autoriza operaciones.

## Selección y transacciones

* `refresh()` toma un stash_snapshot y reconstruye únicamente las filas de esta apertura o cambio de autoridad. Si se pierde acceso se oculta la vista. Teclear, ordenar o filtrar usa la caché local. Cada reproyección descarta selección y propuesta.
* Para transferir se solicita stash_quote con ID de instancia, origen y revisión. Sólo stash_execute decide si se realiza. Se consume la propuesta antes de llamar y se espera changed. Si falla, se vuelve a leer la autoridad.
* Para marcar o retirar protección se vuelve a comprobar acceso, personaje, revisión y marca anterior. Se llama a set_favorite con la intención explícita. Una mochila o alijo lleno no impide esta operación. Las ventas previas quedan invalidadas por Workshop. Se conservan los favoritos al mover una pieza.
* Los filtros viven en el panel hasta Limpiar o su destrucción. Godot libera hijos y conexiones al retirar la vista. No hay temporizadores, nuevos archivos de usuario ni cambios de esquema.
