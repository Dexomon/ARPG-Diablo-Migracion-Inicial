# C-AP6 · Víspera

[Ver las siete clases de frente, perfil y espalda en Blender](lineages_c/vispera.jpg)

En **Crear → Personalizar** o en **Apariencia**, elegir **Femenino → Estilo → Víspera**. Los hombros y parte de la cintura quedan al aire. El corpiño opaco lleva un adorno de clase y dos tiras cruzadas con una joya en la espalda. La prenda inferior cambia el largo de los faldones asimétricos sobre el pantalón. Los cortes dejan espacio detrás para las colas. La coraza añade hombreras y el amuleto cambia el broche. La elección es cosmética y voluntaria.

## Integración tras #594

El nuevo valor local `attire = "vesper"` de `edran-look-4` requiere `sex = "f"`. Al pasar a masculino se vuelve a Clásico y se deshabilita Víspera. Se rechaza la combinación incompatible en datos cargados. No se cambian los valores predeterminados ni los perfiles anteriores. Las versiones previas, incluida #594, no reconocen este valor. Probar con una copia y volver a Clásico antes de regresar a #594.

El recurso compartido `battle_attire.glb` suma 16 mallas para los 18 linajes. Hay tres complexiones, dos variantes de brazos, siete adornos y cuatro faldones. Si falta una pieza requerida se conserva el conjunto clásico completo. El banco contiene 66 mallas y 32.436 triángulos en total. Comparé las posiciones, normales y UV de las 50 mallas anteriores con 41327dce y coinciden byte por byte.

## Reproducción desde godot-prototype

    python3 -B tools/lineages_c/battle_attire.py
    blender -b -t 5 --python-exit-code 1 -P tools/lineages_c/heroine_gallery.py -- --vesper
    python3 -B tests/integration_qa_v2/c_ap2_meshes.py
    python3 -B tests/integration_qa_v2/hero_wardrobe.py
    python3 -B tests/integration_qa_v2/encargo_lineages.py
    python3 -B tests/integration_qa_v2/encargo_playable.py

Pasaron los cuatro verificadores de Python. Se reconstruyó el GLB de forma idéntica y se comprobaron normales, UV y referencias de 64.512 combinaciones de Víspera (7 clases × 18 linajes × 64 máscaras de equipo × 2 estados de casco × 4 largos). El verificador también recorrió 64.512 combinaciones de Arena y Solsticio. Son comprobaciones de datos. Blender renderizó 21 vistas humanas sin equipo en pose fija. La primera revisión mostró las tiras parcialmente ocultas. Ajusté los anclajes y revisé la segunda lámina.

## Pendiente en Godot para PC con A

    godot --headless --path . --script res://tests/integration_qa_v2/c_ap5_attire.gd

Se amplió la prueba de editor, compatibilidad, reversión, JSON y montaje de piezas. No se ejecutó Godot. Verificar guardar y reabrir un personaje descartable, cancelar una edición, alternar sexo y linaje en creación, equipar coraza y amuleto, recuperar Clásico y comprobar faldones, colas y brazos al correr, esquivar y atacar con armas de dos manos. Revisar el PCK de Windows.

## Revisión de silueta

Se añadieron dos secciones al corpiño para redondear el perfil. El tejido opaco y los adornos siguen la misma curva antes de calcular las normales. Frente a a44e4919 cambiaron las tres mallas de torso y los siete adornos de clase. Se compararon las posiciones de las otras 56 mallas y coinciden. Pasaron otra vez los cuatro verificadores y se regeneraron las 21 vistas en Blender.

## Seguimiento para A · NPC

Para una próxima entrega, admitir modelos masculinos y femeninos en la población de cada linaje. Conservar la identidad y el vestuario de los personajes con nombre. En habitantes ambientales, elegir la variante de forma reproducible junto con la ropa y mantenerla al volver al pueblo. Pendiente de implementación y revisión con A. Esta entrega solo cambia el atuendo de las heroínas.
