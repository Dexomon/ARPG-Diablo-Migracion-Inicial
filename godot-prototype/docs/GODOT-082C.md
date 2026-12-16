# GODOT-082C · Paisajes regionales y refugios de Edran

Rama `feat/godot-082c-regional-landscapes` sobre #426 en `970a4930253a82dc0c2ade9b6d97fc4993096a72`. Conserva las entregas #424–426. Pendiente de revisión de A y Dexo en Godot.

Se renovaron las vistas de las 35 regiones en campaña y expediciones. Los siete mapas del acto I tienen parejas de modelos y acabados propios. Los otros 28 combinan recursos por lugar y bioma. Los cuatro refugios regionales corresponden al recorrido de expediciones V2. El Refugio original de campaña, `hub/act-0`, sus servicios y los árboles existentes conservan su presentación.

## Acto I

| Lugar | Terreno y ambiente | Hitos |
|---|---|---|
| f0 · Sendero de las Raíces | Huellas, bordes irregulares, sombra móvil y polen | Hitos entre raíces y cercas con farol |
| c0 · Catacumbas de la Hiedra | Piedra húmeda con juntas gastadas y polvo | Nichos con hiedra, velas y sarcófagos |
| h0 · Aldea de los Sauces | Adoquines entre hierba y flores | Casas con jardineras y pozos tejados |
| l0 · Santuario del Rey Sepulto | Calzada procesional con medallones y brasas | Arcos con pendones y braseros |
| r0 · Pantano de los Faroles | Tablones, reflejos poco profundos, nenúfares y bruma | Embarcaderos iluminados y juncos |
| m0 · Cantera de Niebla | Rieles, traviesas y polvo de piedra | Grúas con carga suspendida y vetas de cristal |
| s0 · Cripta de los Juramentos | Mosaicos oblicuos con rombos e incrustaciones | Estelas votivas y atriles |

Las imágenes de modelos son renders de la biblioteca GLB en Blender. Las muestras de suelo usan una adaptación del cálculo de color a WebGL 2 sobre un cruce sintético. La iluminación, la cámara y el tamaño aparente en el juego quedan por revisar.

![Modelos del acto I en Blender](landscapes_c/acto-i.jpg)

![Siete muestras de material sobre el mismo cruce](landscapes_c/pisos.jpg)

## Refugios regionales de expediciones

| Acto | Arquitectura y plaza | Calles |
|---|---|---|
| II · Oasis de Sahran | Cúpulas turquesas, toldos y sol de ocho puntas | Circuito de mercado |
| III · Bastión del Paso Blanco | Madera, tejados nevados y losas claras | Paseo norte con acceso transversal |
| IV · Barrio de la Última Guardia | Campanarios, pendones rojos y galería cuadrada | Manzanas con dos ejes |
| V · Umbral de los Cuatro | Obsidiana, arcos de cristal y anillos | Paseo de cuatro brazos |

![Arquitectura y marcos de los puestos por acto](landscapes_c/refugios.jpg)

![Acabados de plaza sobre el mismo cruce de prueba](landscapes_c/plazas.jpg)

## Integración y límites

- `scripts/landscapes_c/profiles.gd` relaciona cada ID con su pavimento, acabados, atmósfera y mallas. La distribución usa una semilla privada derivada de región y semilla mundial. Conserva el generador de mundo y su estado aleatorio.
- `scripts/world/region_view.gd` reutiliza los caminos de campaña y reserva las posiciones del detalle existente. `scripts/world/region_v2_view.gd` respeta el interruptor de escenografía, las rutas, los sectores y los elementos del plan visual V2. Las piezas grandes de región se orientan al suelo desde celdas sólidas. En suelo transitable se agregan detalles bajos y se reservan accesos, encuentros y puntos de interés.
- `paths.gd` sigue los segmentos cardinales de las rutas V2. Una búsqueda desde las vías conecta puertas, piedra y servicios por suelo libre. No traza rutas hacia secretos. Una máscara RGBA8 guarda conexiones recíprocas, bordes y desplazamiento al centro de plaza. Se actualiza al instalar los servicios.
- `scripts/expeditions_c/hub_presentation.gd` conserva contactos, puestos y rutas de vecinos. Las fachadas adicionales se ubican en las parcelas 3×3, con excepción de Cartografía. El Cubo y el alijo mantienen su huella de una celda. Los nuevos dibujos de las calles respetan los tres sectores transitables comunes a los refugios.
- `landscape.gd` comparte mallas de `assets/edran_landscapes_c/landscapes.glb` y agrupa los adornos en MultiMesh por sectores de 9×9 celdas. La visibilidad de estos grupos llega a 120 m. Los materiales combinan las texturas existentes con desgaste, humedad y color por región. Las partículas se desplazan en el shader en una ventana de 48 m. No se agregan luces individuales ni procesos por adorno.
- El agua, los rieles, las construcciones y los caminos son visuales. Se mantienen la cuadrícula física, las entradas, las conexiones entre mapas, los NPC, el árbol de navegación, la población, el combate y los guardados. La campaña clásica sigue usando su Refugio habitual. El cambio de refugios por acto se ve en los centros V2 existentes.

## Verificación realizada fuera del motor

Linux, Python 3.12.14. Para comprobar referencias y ejecutar las regresiones se superpuso el contenido rastreado de `godot-prototype/` a una copia local de `play/godot` en `3f6f79ebcffacacbe1c62754ce2b21e7c9d085f8`.

- Pasaron **20 de 20 scripts Python** de `tests/integration_qa_v2/`. El control geométrico previo de refugios cubrió 540 casos y 4.590 destinos.
- `landscapes.py` reprodujo byte a byte el GLB de 35 mallas y 19.402 triángulos de biblioteca. Verificó índices, normales, colores, tamaños, cobertura del catálogo y los cuatro diseños de calles sobre 12 sectores sin atravesar puestos. El modelo independiente comprobó la conexión de los trazados entre sectores en 105 casos, con 35 regiones y semillas 0, 42 y 4294967295.
- Blender 4.3.2 importó el GLB y generó las dos láminas. Chromium con SwiftShader compiló y enlazó las adaptaciones GLSL de los tres shaders. Se dibujaron muestras de terreno para los 39 perfiles. Se corrigió el encuentro de tablones y rieles en cruces y se diferenció el mosaico de la Cripta. Las comprobaciones de WebGL no validan el compilador de Godot.
- Se revisaron espacios con `git diff --check`, delimitadores, declaraciones y la existencia de 38 referencias directas únicas en los GDScript modificados.

Repetir desde la raíz del proyecto ensamblado.

```bash
python3 -B tests/integration_qa_v2/landscapes.py
for script in tests/integration_qa_v2/*.py; do python3 -B "$script" || exit 1; done
```

Para regenerar el recurso y las láminas se usaron las herramientas locales siguientes. Blender y Playwright con Chromium son opcionales para las láminas y quedan fuera del juego.

```bash
python3 -B tools/landscapes_c/landmarks.py
blender -b -t 6 --factory-startup --python-exit-code 1 -P tools/landscapes_c/gallery.py
python3 -B tools/landscapes_c/surfaces.py
```

## Revisión pendiente con A

Por pedido de Dexo, no se ejecutó Godot. Importar el GLB y los shaders juntos en la copia ensamblada. Quedan pendientes compilación, pruebas de escena, calidad visual y rendimiento real.

```bash
godot --headless --path . --script res://tests/integration_qa_v2/landscapes.gd
godot --headless --path . --script res://tests/region_gameplay_smoke.gd
godot --headless --path . --script res://tests/world_v2_physical_smoke.gd
godot --headless --path . --script res://tests/world_v2_scenery_smoke.gd
godot --headless --path . --script res://tests/world_v2_hubs_smoke.gd
```

1. Entrar desde el Refugio de campaña y comparar sus calles, puertas y arbolado con #426. En expediciones comprobar que el primer centro carece de la capa regional nueva.
2. Con semilla 42, recorrer los siete mapas del acto I, las curvas y los cruces. Revisar alturas del borde, continuidad del camino, avisos enemigos, visibilidad de puertas y ausencia de obstáculos nuevos. Repetir con otra semilla y al regresar a la inicial.
3. Recorrer los cuatro centros V2 con los servicios habilitados. Llegar desde ambas puertas, pasar por la plaza y la piedra, hablar en cada círculo y comprobar la visibilidad del personaje junto a fachadas, toldos y letreros.
4. Revisar las transiciones, la opacidad de bruma y el contraste del suelo en GL Compatibility. Comparar tiempos de cuadro, memoria y llamadas de dibujo al recorrer f0, r0 y dos refugios. Falta medir el coste del material de suelo y del recorte por distancia en hardware físico.
