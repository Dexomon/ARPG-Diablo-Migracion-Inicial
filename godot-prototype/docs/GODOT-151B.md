# 151B por C · Abismo y cámara de guardián

Sobre #530. En la primera pasada, la cripta de semilla 1 no admitió un altar de tamaño completo. Se añadieron formas compactas de las tres galerías para paredes estrechas y se volvió a ejecutar el modelo. No se permite atravesar un borde para forzar la colocación.

Ejecutado `python3 -B tests/world_v2/dungeon_layout_act5/oracle.py`. Modelo Python, 309 mapas con rutas desde la llegada hasta el jefe, salida y retorno exacto por celdas adyacentes. Las tres variantes produjeron 231, 215 y 147 celdas exteriores de acceso a cámara en total. Los 309 jefes tenían los ocho vecinos dentro de la sala. 91 altares, 136 fosas, 222 ojos y 964 motivos compactos.

Pendiente con A `godot --headless --path . --script res://tests/world_v2/dungeon_layout_act5/smoke.gd`. Validar firmas, alteraciones, perfiles y rutas. Revisar en escena la legibilidad de los umbrales y el giro en torno al guardián. No se han conectado cambios a la vista, los guardados ni la campaña.
