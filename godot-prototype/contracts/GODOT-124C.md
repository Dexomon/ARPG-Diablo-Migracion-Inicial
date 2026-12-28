# GODOT-124C · Recarga de runas

Depende de 123C. Consumidores para revisión de A en la rama apilada.

* `scripts/integration_c/c124_recharge.gd` expone `spend(current: Dictionary, seconds: float) -> Dictionary`. El llamador entrega la cola vacía o el intervalo actual de la habilidad y el tiempo autorizado por `SkillRules.cast_terms` en segundos. Sólo se llama después de autorizar y pagar el uso de las ranuras 0 y 1. No admite datos de guardados o comandos externos.
* Devuelve un diccionario nuevo `{left, duration}`. Si hay una carga pendiente, conserva el tiempo restante. Al gastar la otra, registra la duración asociada al nuevo lanzamiento. Nunca hay más de dos cargas. El avance existente arrastra cualquier fracción sobrante al siguiente intervalo. Al recargar por completo se borra la entrada. `reset()` limpia el estado. Rechazo, retorno de baliza y cambio de ranura sin lanzamiento no encolan nada.
* `change(before: Dictionary, after: Dictionary, resource: String) -> String` compara dos cotizaciones oficiales con el mismo equipo. Devuelve texto vacío ante cotización vacía o sin diferencia. `c122_rune_reader.describe(base: Dictionary, plan: Dictionary, stats: Dictionary) -> String` recibe planes de la misma habilidad y estadísticas efectivas. Devuelve texto vacío sin runa. Las variantes de comportamiento o elemento conservan su descripción. Ninguna consulta escribe en la barra.
* No hay señal, serialización, cambio de esquema o coeficiente nuevo. Las recargas transitorias pertenecen al runtime y siguen indexadas por habilidad.
