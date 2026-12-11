# Recetario de Edran · GODOT-048C

Instanciar scripts/artisan_view_v2/recipe_view.gd dentro del menú de A. Tras ready, refresh({revision:int,recipes:Array}) acepta revisiones crecientes y copia las filas. Cambiar de sesión requiere una instancia nueva. Ocultar el panel y capturar el input de combate corresponde al menú modal de A.

recipe_catalog.gd ofrece forge(workshop, inventory, learned={}) y cooking(). forge consulta WorkshopAuthority.quote("fabricate",{slot}), wallet/stock y capacidad. Reutiliza las siete categorías del panel de artesanos. learned es un diccionario de ID de receta a bool procedente de A. La ausencia de una entrada indica aprendizaje desconocido. El adaptador no adquiere planos. cooking devuelve descripciones de las cinco recetas del catálogo de exploración. Su disponibilidad permanece bloqueada hasta la aprobación de efectos y la integración de autoridad.

Fila: id, artisan, slot, name, description, requirements, outcome ("fixed"/"random"), learned (bool o null), eligible (bool), materials (filas id/name/owned/required; owned puede ser null), action y fields. Para herrería los IDs son forge/{slot}; para cocina, cook/{id del catálogo}. Los precios, materiales y fondos se obtienen del proveedor. Revisar y confirmar emite una única recipe_requested({revision,recipeId,action,fields,materials}) por revisión. A debe verificar sesión, permisos, contacto, aprendizaje, capacidad y coste vigentes antes de ejecutar y responder con un snapshot fresco.

service_requested("socket") abre el flujo de engarces de 045C. service_requested("combine") dirige al flujo de combinación del taller integrado. Son solicitudes de navegación. La autoridad de selección, combinación y gasto permanece en el taller real.
