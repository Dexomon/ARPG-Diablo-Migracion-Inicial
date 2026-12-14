# GODOT-069C · Seguimiento de contratos de Expediciones

Entrega sobre #398, `0e30fa2`. Cubre parte de las necesidades de orientación de B y presentación de D. No sustituye sus entregas. No se modifican las ofertas, reglas de progreso, permisos de viaje, premios ni persistencia.

## Recorrido

1. Aceptá un contrato en el refugio. Se destaca el último aceptado. En Esc podés elegir otro activo o quitar el seguimiento. El número coincide con el orden del tablón. Al cobrarlo se elimina de la lista.
2. En el campo la brújula busca enemigos vivos o pendientes del arquetipo correspondiente. Las ubicaciones candidatas de otras regiones dependen del grafo accesible de la expedición y los perfiles permitidos. No se generan mapas remotos ni aparecen nuevos enemigos. H conserva el regreso al refugio y permite cambiar el destino local.
3. Para actividades, el piloto usa el nivel fijado al crear cada región. La brújula busca ruinas compatibles y sólo indica la celda del umbral cuando la niebla ya se levantó. Se conserva el control de entrada y de sitios consumidos de A. Los portales muestran el nombre de la zona en lugar de su código.
4. Al completar vuelve a orientar al refugio y al tablón. Cobrar sigue siendo una acción explícita. El seguimiento sólo dura esta expedición. En fisuras el indicador de la actividad tiene prioridad en el HUD.

La lista de ofertas puede incluir objetivos sin zona regional disponible. Por ejemplo, los perfiles del primer acto no incluyen élites. Al iniciar directamente a nivel 15 los contextos de ruinas de ese ejemplo no ofrecen Cripta. En el HUD se indica que no se halló ruta regional y se puede cambiar de objetivo. No equivale a declarar imposible el contrato. La victoria en otras actividades también puede generar bajas válidas. El selector de contratos no intenta conceder desbloqueos.

## Verificación

`python3 tests/integration_qa_v2/contract_routes.py` modeló el catálogo de una expedición nueva en 70 niveles, con siete clases de destino más el regreso. Hubo 11 456 combinaciones origen/objetivo/nivel con ruta potencial y 1984 sin zona compatible. Incluye objetivos que el tablero puede no ofrecer. Es una comprobación de conectividad y perfiles de datos. No demuestra un recorrido real ni la presencia de ejemplares en una semilla. Se comprobó el diff y las referencias estáticas.

Pendiente con A y Dexo, sin ejecución de Godot en esta entrega. Usar `godot --headless --path . --script res://tests/integration_qa_v2/contract_tracker.gd` en la distribución importada. Probar cinco contratos, dos objetivos de igual tipo, cambio y cancelación de seguimiento, muerte del último objetivo local, puertas bloqueadas, entrada oculta y gastada, completar y cobrar con mochila llena, subir de nivel, volver y cargar una expedición nueva.
