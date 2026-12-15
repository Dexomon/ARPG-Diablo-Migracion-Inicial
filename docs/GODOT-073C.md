# GODOT-073C · Enemigos, intención y esquiva

Entrega sobre #402. Incluye el comportamiento de los grupos de Expediciones, detalles de criatura, respuesta visual al daño y lectura de ataques. No requiere cambios de mundo, botín, estadísticas ni guardados.

![Seis ejemplos con ornamentos, composición estática de Blender](arsenal_c/criaturas.jpg)

## Cambios

- Seis adornos ligados a la cabeza o al abdomen de doce recursos de criatura compatibles. Dos emblemas se usan en líderes, élites y jefes. Los modelos alternativos conservan su arte. Cada adorno tiene hasta dos superficies. Se comparten las escenas y cada ejemplar mantiene su pose.
- Inclinación durante la preparación, retroceso al recibir daño y postura de aturdimiento. Sólo se anima el padre visual. La forma de suelo sigue fijada hasta la resolución.
- En grupos de Expediciones, una colisión frontal con otro enemigo habilita dos sondeos laterales. El desvío dura hasta 340 ms y se vuelve a evaluar pasados 490 ms. Cuando se pierde visión sigue actuando la navegación existente. Tras resolver una línea o un círculo, el atacante de distancia puede desplazarse en la recuperación, alternando el flanco si falló. Se conserva la reducción de velocidad y el bloqueo por aturdimiento. No se agregan enemigos ni se cambian los tiempos, probabilidades o daños.
- El HUD de Expediciones prioriza el impacto más próximo entre las áreas anunciadas que contienen al personaje, aunque éste apunte a otro enemigo. Muestra forma, origen, segundos estimados, progreso y estado de esquiva. Se reutiliza la consulta de foco y el mismo predicado geométrico que usa el ataque. Se actualiza con el HUD, aproximadamente cada 100 ms. Una pared, el movimiento o la invulnerabilidad pueden impedir el impacto.
- Se admite solicitar una esquiva en los últimos 140 ms del ataque básico. Se comprueban el fin del ataque, el menú y los 25 puntos de aguante. Se concede un paso de física al vencimiento de la solicitud por el orden de actualización. La entrada caduca al abrir el inventario, morir o reiniciar. La esquiva no cancela el golpe básico ni se encadena automáticamente. Se muestra «Esquiva» una vez si un intento de daño positivo coincide con la ventana invulnerable.

## Evidencia

En el proyecto ensamblado

```sh
python3 -B tools/arsenal_c/beasts.py
python3 tests/integration_qa_v2/arsenal_creatures.py
blender -b -t 4 --factory-startup --python-exit-code 1 --python tools/arsenal_c/lineup.py -- --bestiary
```

Verificados en archivos los doce anclajes y ocho GLB distintos y reproducibles, además de los 33 del arsenal. Blender 4.3.2 importó seis ejemplos y generó la imagen. Se comprobaron diferencias de Git, dependencias directas y los verificadores Python existentes de rutas, arte, enlaces, formaciones, contratos e instancias. Son verificaciones estáticas y modelos auxiliares. El ajuste de cada clase y criatura en el motor, la IA y los tiempos reales quedan pendientes. No se ejecutó Godot por petición del propietario.

## Prueba pendiente para A y Dexo

1. En Expediciones entrar en un pasillo con dos grupos, retroceder hasta una esquina y comprobar separación, navegación y ausencia de vibración. Inmovilizar y ralentizar a un atacante de distancia, comparar un disparo fallido y un acierto.
2. Superponer ataques, seleccionar otro enemigo y salir del área más inmediata. Comprobar la actualización de la alerta y el pulso de jefe. Comprobar legibilidad con controles, avisos de grupo y pantallas pequeñas.
3. Pulsar Espacio al inicio y al final del ataque, con y sin aguante. Confirmar un único gasto, que se conserve el impacto y que no haya esquiva pendiente al salir de un menú o cambiar de zona.
4. Revisar los modelos y emblemas en reposo, movimiento, impacto y muerte. Medir coste de GPU y física con grupos numerosos antes de integrar.
