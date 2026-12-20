# 153B por C · Quince historias para el diario

Sobre #532. Una limpieza, una cacería de guardián y una reliquia en cada acto. Por ejemplo, en La veta roja los mineros vuelven a responder desde la roca al despejar las galerías. En La memoria de la sal se propone buscar un espejo en una cámara lateral. La búsqueda aún no se puede completar en V1.

Ejecutado `python3 -B tests/world_v2/dungeon_objective_pool/routes.py`. El modelo Python verificó 175 mapas por tipo, 525 en total. Todos los objetivos eran alcanzables desde la llegada y desde la salida antes de abrir el atajo glacial opcional. Para reliquias se comprobó toda la superficie nueva, sin solapamientos con enemigos.

Pendiente con A `godot --headless --path . --script res://tests/world_v2/dungeon_objective_pool/smoke.gd`. Verificar derrota anticipada del jefe, baja duplicada, devolución, estado final y rechazo de reliquias. No se alteró la interfaz ni se habilitó el catálogo en el juego.
