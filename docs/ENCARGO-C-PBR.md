# Materiales PBR del terreno

Entrega C sobre las instancias de #562, base eaeb5ed2. La iluminación del terreno depende de su orientación, rugosidad, humedad y material. Se conservan los colores de cada región, las señales, los motivos del pavimento y la emisión de las vetas. La entrega abarca el shader regional de suelos, vías, taludes y muros. Los personajes, el equipo, los edificios independientes y el Refugio original conservan sus materiales.

## Recursos

Siete materiales de 1024 × 1024 con tres mapas cada uno. Tierra de bosque, arena, escarcha, caliza, basalto, madera y grava. Los 21 PNG ocupan unos 29 MiB. Android y escritorio usan el mismo detalle. El selector de `scripts/landscapes_c/pbr.gd` asigna dos juegos de texturas por superficie, uno al fondo y otro al camino. Godot puede reutilizar texturas entre ambos.

- Albedo sRGB, sin dirección de luz pintada, modulado por el color local.
- Normal lineal derivada de las alturas periódicas. El shader usa los canales rojo y verde para orientar el detalle respecto del mundo y calcula las normales de las laderas a partir del mismo desplazamiento de sus vértices.
- ORM lineal con oclusión ambiental, rugosidad y metalicidad. Los siete materiales de base son dieléctricos. Los rieles y remaches tienen una máscara metálica específica. La humedad suaviza el relieve y reduce la rugosidad.

La geometría de juego, colisiones, aparición de enemigos y guardados quedan fuera de esta entrega.

## Evidencia y reproducción

Desde la carpeta del proyecto, el generador opcional usa NumPy y Pillow. El motor consume directamente los PNG. No se instalaron dependencias.

```sh
python3 -B tools/landscapes_c/bake_pbr.py
python3 -B tests/integration_qa_v2/pbr.py --pixels
python3 -B tools/landscapes_c/surfaces.py --output /tmp/edran-pbr
python3 -B tools/landscapes_c/surfaces.py --banks --output /tmp/edran-pbr
```

- La comparación píxel a píxel cubrió los siete juegos de mapas, normales, rangos y continuidad en los bordes. Se ejecutaron 40 scripts Python de integración en el proyecto montado de prueba, con 40 aprobados.
- Chromium y Playwright con WebGL 2 y SwiftShader renderizaron 51 muestras sintéticas. Incluyen 35 regiones, 4 plazas, 6 muros y 6 pendientes. La prueba adapta el shader a GLSL ES y emplea una luz de referencia. Permitió detectar y suavizar las facetas de las pendientes. [Caminos](landscapes_c/pbr-caminos.jpg) y [pendientes](landscapes_c/pbr-laderas.jpg).
- Queda pendiente la verificación en Godot por A y Dexo. Con los recursos importados, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/regional_pbr.gd`. En juego revisar las tablas y el agua en r0, rieles en m0, escarcha en f2 y reflejos en f4, especialmente en giros y uniones entre sectores. Falta medir rendimiento y memoria en dispositivo.

Para integrar usar el PR de fuentes. La rama test/edran-android contiene una copia montada solo para prueba.
