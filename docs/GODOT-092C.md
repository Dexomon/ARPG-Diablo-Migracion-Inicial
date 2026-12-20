# 092C · Bestiario de campaña

![Galería en Blender de las 32 variantes base](bestiary_c/enemies.png)

La galería es una lámina de estudio a escalas individuales. La cámara y la iluminación del juego serán diferentes.

## Entrega a A

Sobre cc357c83, copiar las rutas de este PR relativas a godot-prototype. Incluye las 22 familias y los cinco jefes. El registro actual conserva la selección de bioma, variantes, procedencia, orientación y nivel de detalle. El adaptador de Enemy busca el GLB equivalente por ruta de origen, con recurso previo de reserva cuando la importación nueva no está disponible. El enemigo de entrenamiento usa la variante de cripta. Se mantienen los indicadores de rango independientes y se reemplazan las coronas y cascos antiguos por piezas ya incluidas en el modelo. Sin alterar valores, hitboxes, horarios de ataque, partidas ni contenido de Expedición. Cualquier consumidor compartido de Enemy hereda el cambio visual.

32 diseños con atlas de 256 × 256 incluidos en los GLB. Los materiales usan el orden del vestuario de los habitantes, el mismo modelado por anillos y piezas facetadas, cuero, tejido, metal y escamas. Las 18 variantes ligeras conservan los mismos atlas. Un material por modelo, una superficie por malla. El gólem glacial conserva la piel de 11 huesos y las matrices de enlace. El generador parte de los archivos originales locales y no los reescribe.

## Evidencia

- Desde la raíz del proyecto se regenera con `python3 -B tools/bestiary_c/forge.py`. Para comparar con lo publicado ejecutar primero `python3 -B tests/integration_qa_v2/bestiary.py`.
- 79 identidades en el registro, 50 GLB reproducidos byte a byte, 32 texturas diferentes y 1269 canales con igual nombre de clip, destino, interpolación y muestras. Las 18 parejas suman 21.708 triángulos en detalle normal y 12.214 en reducido. La cifra no mide FPS.
- Blender 4.3.2 importó los 50 GLB. `blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/bestiary_c/gallery.py -- /tmp/enemies.png` genera la lámina. Se corrigieron las túnicas largas y la escala de las patas del huargo en la primera revisión. Render final con Cycles sin reducción de ruido.
- Copia de 5c3905bc más el parche relativo de este PR, 25/25 scripts Python en tests/integration_qa_v2.
- Por pedido de Dexo queda pendiente Godot. Tras importar, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/enemy_models.gd` y repetir enemy_attacks.gd, tests/world_detail/guardian_smoke.gd y tests/smoke.gd. Revisar entrenamiento, hordas en movimiento, selección, muerte, golpes y jefes. Verificar tiempos de carga, distancia de cámara, memoria de texturas, clipping de armas y coste de dibujo en hardware real. El servicio de despliegue lo coordina A.
