# GODOT-171B · Una búsqueda por mapa y paridad de rutas de 095B

Sustituir waypoint_acceptance.gd y su smoke en 130A.4 o 135A.1. project conserva firma y salida. probe(zone_id,seed,level,contexts) genera internamente el mapa regional y evalúa el caso normal y el bloqueo de la piedra sobre la misma geometría. El mapa no lo proporciona un tercero. Se audita con Fixture.audit y se proyectan únicamente las ocupaciones que impiden el paso, conservando validación de rectángulos e IDs. Los hubs usan HubServices sin modificarlo.

Un BFS desde la piedra da el primer padre para cada puerta. Desde la entrada se elige el primer vecino de profundidad decreciente en el orden de Secret.DIRS. Invertir directamente el camino del padre cambiaría desempates. Los contadores de probe cubren los casos regionales y excluyen la auditoría de conectividad de Fixture y las 40 referencias.
