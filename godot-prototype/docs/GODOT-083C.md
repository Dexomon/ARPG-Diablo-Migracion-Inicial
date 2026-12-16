# GODOT-083C · Hitos regionales y paisajes en movimiento

Rama `feat/godot-083c-act-landmarks` sobre #427 en `0fef19f836e4eca75617a01369b28aec703088a7`. Conserva la pila anterior. El Refugio original y los árboles quedan intactos. A y Dexo tienen pendiente la revisión en Godot.

[Video de ocho piezas móviles en Blender](landscapes_c/movimiento.mp4) · [Suelos del acto I](landscapes_c/pisos.jpg) · [Plazas de actos II a V](landscapes_c/plazas.jpg)

## Qué cambia al explorar

Cada una de las 35 regiones tiene un acabado de suelo propio. En el acto I se suman hojas acumuladas al borde de los senderos, pequeñas ondas en el pantano, grietas en los suelos antiguos y fragmentos de piedra en la cantera. Los cuatro actos siguientes reciben 28 hitos nuevos. La tabla sigue las filas de la lámina de izquierda a derecha.

| Zona | II · Desierto | III · Montaña | IV · Ciudadela | V · Vacío |
|---|---|---|---|---|
| Campo | Reloj solar | Paso con banderines | Chimeneas | Arco fracturado |
| Galerías | Arco con campanas | Agujas de hielo | Rueda hidráulica | Anillos concéntricos |
| Asentamiento | Caravana de tres lunas | Torre de vigía | Puesto de máscaras | Altar con cadenas rotas |
| Santuario | Sol partido | Corona de hielo | Trono vacío | Trono de la ruptura |
| Ruinas | Acueducto | Viaducto helado | Archivo de sellos | Islas suspendidas |
| Mina | Vagoneta y sal roja | Forja de montaña | Crisol de fundición | Venas de cristal |
| Cámara | Pabellón de vidrio | Telescopio | Rosetón | Rostro de titán |

![Biblioteca de modelos de los actos II a V renderizada en Blender](landscapes_c/vistas.jpg)

La aguja del reloj solar, la rueda y los anillos giran. El telescopio oscila sobre su eje. Flotan el cristal de la corona, el del umbral, el del pacto y los islotes. Se mueve la parte correspondiente de cada modelo. El video reproduce sus pivotes, ritmos y desplazamientos en Blender con una cámara y posiciones de galería. El juego calcula la fase de cada instancia según su posición en el mundo.

![Muestras de suelo de los actos II a V con un cruce sintético en WebGL 2](landscapes_c/climas.jpg)

## Montaje

- Tomar juntos `assets/edran_landscapes_c/vistas.glb`, `strata.png` y los cambios de `scripts/landscapes_c/` sobre #427. Las dos vistas de regiones de 082C siguen siendo los puntos de entrada. Se mantienen las carreteras, cruces y plazas de esa entrega.
- `vistas.gd` filtra por región y busca celdas sólidas que miren al suelo libre de frente o de costado. Favorece los caminos visibles en las cuatro celdas siguientes. Excluye las reservas recibidas, separa copias por un mínimo de siete celdas y limita el total a 14 por visita. Desempata por zona, semilla y coordenadas. Puede omitir un hito cuando faltan soportes libres.
- `landscape.gd` reutiliza los lotes MultiMesh por sector de 082C. Las piezas móviles se agrupan por separado, con el mismo anclaje que la base. `scenic.gdshader` transforma vértices y normales con los parámetros de `MOTION`. El margen adicional de recorte cubre el giro de la aguja. No hay actualización por objeto en GDScript.
- `strata.png` es una textura de datos periódica de 512×512. Los canales guardan hojas y fragmentos, distancias a fracturas y ondulaciones de arena. `terrain.gdshader` combina esta textura con los materiales existentes. La nieve conserva huellas decorativas, las forjas tienen grietas incandescentes y en el Vacío las vetas pulsan. La humedad, el calor y los cristales son visuales. No causan daño, no otorgan recursos y no cambian navegación, encuentros, colisiones ni guardados.

## Evidencia fuera de Godot

En Linux y Python 3.12.14, sobre copia de `play/godot` en `3f6f79ebcffacacbe1c62754ce2b21e7c9d085f8` con la fuente de la rama superpuesta, pasaron **21/21 scripts Python** de `tests/integration_qa_v2/`. Se revisaron además 17 referencias directas de GDScript, delimitadores, declaraciones y `git diff --check`.

- El GLB nuevo y la textura se regeneraron byte a byte. La biblioteca contiene 28 bases y 8 piezas móviles, con 22.820 triángulos en total. Se validaron índices, normales, colores y límites geométricos de cada mecanismo durante el recorrido completo respecto de su propia celda.
- El modelo geométrico independiente comprobó la continuidad de 105 redes con semillas 0, 42 y 4294967295. En los 84 casos de los actos II a V hubo espacio de pared cerca de caminos antes de considerar las reservas locales de cada visita. Esto verifica la geometría de los mapas. Falta ejecutar el selector GDScript con todas las reservas reales.
- Blender 4.3.2 renderizó la biblioteca y la demostración de 100 fotogramas, 960×480 a 20 FPS. Chromium y SwiftShader compilaron las adaptaciones GLSL de tres shaders y produjeron muestras de color para los 39 perfiles. Estas imágenes no son capturas de Godot. La velocidad del video es la de reproducción.

Desde la raíz del proyecto ensamblado se puede repetir la validación sin instalar paquetes.

```bash
python3 -B tests/integration_qa_v2/landscape_vistas.py
python3 -B tests/integration_qa_v2/landscapes.py
for script in tests/integration_qa_v2/*.py; do python3 -B "$script" || exit 1; done
```

Herramientas de autoría opcionales. Las láminas y el video usan Blender, FFmpeg y Playwright con Chromium disponibles en el entorno de edición.

```bash
python3 -B tools/landscapes_c/ground.py
python3 -B tools/landscapes_c/vistas.py
blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/landscapes_c/gallery.py -- --vistas
blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/landscapes_c/gallery.py -- --motion-preview
python3 -B tools/landscapes_c/surfaces.py
```

## Pendiente para A y Dexo

Por indicación del propietario no se ejecutó Godot. Importar el GLB y la textura, compilar los shaders con GL Compatibility y ejecutar las pruebas de escena en el proyecto ensamblado.

```bash
godot --headless --path . --script res://tests/integration_qa_v2/landscapes.gd
godot --headless --path . --script res://tests/world_v2_physical_smoke.gd
godot --headless --path . --script res://tests/world_v2_scenery_smoke.gd
godot --headless --path . --script res://tests/region_gameplay_smoke.gd
```

1. Entrar con semilla 42 a f0 y r0. Comprobar hojas, pasarelas, círculos de interacción y visibilidad de los avisos de ataque. Volver al Refugio de campaña y a `hub/act-0` para comparar con #427.
2. Recorrer los caminos junto a muros de f1, s2, c3 y c4. Revisar la aguja, el telescopio, la rueda y los anillos desde los bordes de cámara. En l2, f4, h4 y r4 comprobar los cristales y las islas flotantes. Cambiar de zona y volver para verificar estabilidad de posición.
3. Comparar el terreno de f1 y c1, las huellas de f2, las grietas de m3 y las vetas de m4. Comprobar que no confundan con indicadores de peligro. Medir memoria, tiempos de cuadro y llamadas de dibujo antes de integrar.
