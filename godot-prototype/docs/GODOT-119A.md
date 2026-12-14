# GODOT-119A — Historial terminal de actividades
Base 118A b03210bae6ea61600de2486826e7cb3afe37c3b7.
- CombatPreview conserva los resultados terminales de cada fisura al regresar y el saldo inicial de piedras. Nueva expedición y carga de personaje reinician este historial, como antes.
- edran-v2-activities-1 valida serial continuo, seed por ejecución, dificultad, clase, piedra consumida por extrema, terminal válido, coincidencia de premios con recibos liquidados, resultado de mazmorra contra entrada regional visitada y spawns canónicos y último informe derivado.
- El codec no genera recompensas, no acepta una actividad en curso ni escribe en disco. El historial de resultados se conserva en memoria; falta conectarlo al checkpoint completo. No certifica autenticidad frente a manipulación externa.
- Se amplía la suite de fisura real con victoria, abandono, retorno, JSON y rechazo de historia/piedras/informe alterados. No se afirma prueba de motor hasta gate acumulativo. El modo piloto Tormento sin economía continúa fuera del alcance del checkpoint.
