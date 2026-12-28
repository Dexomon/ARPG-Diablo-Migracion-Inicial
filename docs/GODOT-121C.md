# 121C · Arcanista, Paladín y Asesino

Base #575 508b8bdb. En el grimorio se ven duración, intervalo, escudo,
invocación, radio del meteoro, salto de fase, bonificaciones activas y
niveles que faltan. El coeficiente cambia con el nivel en los efectos
confirmados. No se cambia el daño. Revertir este commit mantiene 120C.

En Rayo, MX_INFO indica medio ancho de 16 píxeles, equivalente a 0,5 m.
El filtro ejecutado por _special comprueba menos de 0,9 m a cada lado.
Se muestra el ancho total real de 1,8 m y se conserva la geometría del juego.
Pendiente decidir con A si actualizar los metadatos compartidos.

53/53 scripts Python del montaje y git diff --check correctos. Las 60
habilidades cubren 35 tipos y 1.080 combinaciones de referencia, incluyendo
cinco runas, opción sin runa y tres contextos de reducción.
Se ejecutó el primer comando. Los otros dos quedan para A.

```sh
python3 -B tests/integration_qa_v2/c121_context.py
godot --headless --path . --script res://tests/integration_qa_v2/c121_context.gd
godot --headless --path . --script res://tests/skill_execution_core/gameplay.gd
```

Probar en el Refugio con y sin equipo. Verificar al nivel 1 que los requisitos
informan cuántos niveles faltan, y al 70 los cambios de runa. Comprobar el
ancho efectivo del rayo en el campo con blancos a ambos lados del límite.
La geometría y las resoluciones no se probaron en motor aquí.
