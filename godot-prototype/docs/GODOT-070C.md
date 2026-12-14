# GODOT-070C · Regreso y liquidación de fisuras

Entrega para revisar con A sobre #399, `ec2f4a6`. Aplicada a Expediciones. El piloto, RiftRun y el taller conservan la autoridad. Este bloque cubre parte de las necesidades de presentación de D sin cerrar sus tareas.

## Acciones y límites

- La entrada a una extrema requiere confirmación, con foco inicial en cancelar. El menú distingue el nivel de la fisura de la dificultad del personaje, muestra el límite de tiempo y las piedras de sesión. El piloto vuelve a comprobar la entrada y cobra después de iniciarla.
- Tras vencer al Guardián, la brújula dirige al portal de salida. Tras agotar el tiempo indica la entrada. Las mazmorras con salida abierta también aprovechan esa guía. Se mantiene el requisito de proximidad y E. Se reutilizan los pasos transitables de B en el plano inmutable del interior, sin consultar ni invalidar las rutas de combate.
- El regreso confirmado de una fisura muestra resultado, tiempo, coste de entrada, recepción de ingresos y entrega del objeto. Una derrota sin retorno se presenta en el menú de caída. No se concede premio de fin de actividad por retirada, derrota o tiempo agotado.
- La actividad puede terminar con éxito y seguir pendiente la entrega de su pieza. El informe distingue recibo ausente o incompatible, liquidación en espera, pieza pendiente y entrega registrada. No deduce importes a partir del saldo ni concede recompensas. Las piezas, recibos y premios de gema disponibles en total pertenecen al personaje, no se atribuyen automáticamente a la última fisura.
- Al volver al juego se reanudan los reintentos ya existentes. En el refugio, Esc → Última fisura vuelve a consultar el recibo. El historial visual sólo conserva la última fisura de la expedición. No persiste al cargar otro personaje.

## Comprobaciones y siguiente paso

`python3 tests/integration_qa_v2/instance_routes.py` reconstruyó en Python sólo el suelo de los tres tipos de mazmorras usando las dimensiones de catálogo y 101 semillas por tipo. Hubo 303 mapas y 270 038 pares celda/destino alcanzables entre entrada y salida. Es evidencia del modelo geométrico, sin movimiento de actores. Se revisaron referencias y diff.

No se ejecutó Godot por pedido del propietario. Para A y Dexo queda `godot --headless --path . --script res://tests/integration_qa_v2/rift_report.gd` desde la distribución importada. El script usa RiftRun, recibos de prueba explícitos y nueve layouts del generador. No reemplaza el recorrido de juego.

Probar el modo normal y la extrema de nivel 1 desde Maestro. Cancelar y comprobar las piedras, confirmar y verificar un único débito. Probar abandonar, perder, agotar el tiempo y ganar con la mochila llena. Volver, liberar espacio, verificar la entrega una sola vez, reabrir el informe y guardar. Confirmar que no se reutiliza el informe al volver de una mazmorra ordinaria o al cargar. Revisar visibilidad de la flecha en las esquinas y foco en pantalla pequeña.
