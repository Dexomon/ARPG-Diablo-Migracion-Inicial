# GODOT-068C · Ritmo de los encuentros regionales

Entrega sobre #397, fuente `a4143e5`. Alcance exclusivo de Expediciones en regiones. Los grupos del piloto técnico, la campaña y las oleadas de fisura siguen como antes.

## Qué cambia al jugar

Antes, cualquier élite forzaba la misma escolta. Ahora el grupo puede adelantar la guardia o abrir paso con el élite. Los grupos sin élite rotan entre Avalancha, Pinza, Segunda línea, Media luna y Relevos. Cortina requiere una combinación de distancia y corto alcance. Sólo los patrones existentes de línea y área se consideran de distancia. El apoyo sin ataque específico conserva el comportamiento del motor.

La decisión usa la semilla y la identidad completa del grupo. El orden material de llegada depende además del camino, los obstáculos y la posición del jugador. Un segundo contacto en menos de 1,6 segundos demora hasta 700 ms a quienes ya tenían espera, con máximo de 2,8 s desde la alarma. La primera criatura que da la alarma sale enseguida. Un impacto directo, entrar a 7 m o dos bajas permiten romper la espera. El reloj común de la región se detiene al pausar. Las reservas dormidas no reinician la espera al despertar.

El HUD muestra la formación del objetivo y cuántos miembros siguen vivos respecto del grupo al entrar. Avisa al eliminar al último miembro de esa visita. No da premios. Si hubo bajas en una visita anterior se replanifica según los supervivientes, sin desplazar a los restaurados. Se conservan las celdas reservadas, IDs, posiciones de restauración, cantidad, límite por lote, alcance de persecución, afijos, velocidades, daño y recibos originales. No se crean refuerzos extra.

## Verificación

- Ejecutado `python3 tests/integration_qa_v2/encounter_data.py`. El modelo independiente recorrió 3150 combinaciones de 35 regiones, diez IDs de grupo, tres semillas y tres composiciones. Las ocho alternativas fueron seleccionables. Valida los datos y la selección calculada en Python. No mide frecuencia real de apariciones.
- Sin ejecución de Godot por pedido del propietario. Para A y Dexo queda `godot --headless --path . --script res://tests/integration_qa_v2/encounter_rhythm.gd` en la distribución importada. Comprueba posiciones, identidad, restauración, permutación, límites y apertura temprana.
- Probar además encuentros consecutivos, esquinas sin visión, retirada, pausa con reserva y regreso con supervivientes. Contrastar la legibilidad de la composición y el tiempo de eliminación. Los tiempos de espera son candidatos de movimiento sujetos a playtest.

Apoyo a las necesidades de B de variedad y distinción de roles. No se cierran 162B/163B ni se modifica el catálogo de B.
