# Cinco caminos vecinales

Desde la piedra del campo exterior, caminar a la derecha hasta el cartel. Visitar Saucebruma (aljibe), Calderroja (horno), Nevaclara (cristales), Broncealto (meridiano) y Veloquieto (órbitas). Hay 35 viviendas, 5 iglesias, 15 puestos atendidos, patrullas peatonales, caminantes y conversaciones. Los edificios son exteriores. Los personajes identificados admiten encargos futuros sin publicar objetivos falsos.

Ejecutado `python3 -B tests/integration_qa_v2/encargo_villages.py`. En una cuadrícula de medio metro con margen de 40 cm se alcanzaron las 40 fachadas, los 15 interlocutores y las cinco salidas. El modelo de referencia sólo cubre los obstáculos fijos.

Pendiente con A `godot --headless --path . --script res://tests/integration_qa_v2/encargo_villages.gd` y prueba visual de acceso, pausas, cámara, conversación y vuelta. Revisar reactivación de enemigos y marcadores, sin curación al regresar ni descubrimiento del anexo como casilla regional.
