# 150B · Ciudadela

`res://scripts/world_v2/dungeon_layout_act4/citadel.gd` conserva el contrato y las firmas de [148B](GODOT-148B.md) para `dungeon-variant/3/{crypt,ruins,caverns}`. Versión edran-citadel-galleries-1.

Cada elemento de branches incluye through y galleryPath. Si through es verdadero, el camino sale de una boca y vuelve por otra de la misma sala. Si es falso, llega al fondo de una cámara lateral y la vuelta es por el mismo camino. Las celdas intermedias siempre pertenecen a la ampliación. Solo se consideran formas cuyos contactos con el piso coincidan exactamente con las bocas de la plantilla. Ningún desvío abre puertas ni conecta salas bloqueadas.
