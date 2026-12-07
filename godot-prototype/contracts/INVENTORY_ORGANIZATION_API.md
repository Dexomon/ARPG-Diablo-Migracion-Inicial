# Organización de inventario

organization_panel.gd hereda configure(provider,action), toggle(), refresh() y el protocolo de confirmación de StashView. El proveedor combina STASH_VIEW_API y favorites. La UI opera por ID del original, incluso con nombres iguales. Ordenar o filtrar sólo cambia las filas presentadas.

favorites.gd.empty(characterId) crea el candidato inicial. restore(state,view) valida schema edran-favorites-1, personaje, revisión entera segura (incluido JSON integral), IDs únicos y propiedad verificada en bolsa, equipado o alijo. Devuelve copia canónica o {}. A decide cuándo se trata de un perfil anterior sin este campo. Un fallo de restauración debe bloquear la operación; nunca reemplazar un estado corrupto por empty.

quote(state,view,cmd) y commit(state,view,quote) proponen un nuevo estado sin escribir. cmd={kind:"favorite",value:bool,itemId,characterId,revision,favoriteRevision}. A confirma el commit y persiste de forma atómica con la revisión de propiedad, y después actualiza el proveedor. move conserva el contrato 029C.

guard(state,view,cmd) devuelve {allowed,reason} como condición **adicional** de protección, no como autorización del taller. A construye cmd a partir del tipo y del ID de instancia del comando real dentro de la transacción, con ambas revisiones vigentes; jamás tomar un indicador de favorito o la decisión de la UI. Aplicar antes de salvage, extract, ascend, transmute y reforge desde todas las entradas. Revalidar al ejecutar, incluso después de cotizar. El taller debe comprobar sus reglas normales. No se ha identificado un comando de venta en su API. Una acción no cubierta se rechaza al consultar guard.
