# C-AP7 · Habitantes de Edran

Base de trabajo 154A.1 de A, fuente `75a35b56c33c5e03f6b89e4ba61cca93aae63cee`, distribución `ed2fb02caa38b013339bedaa8662eb0c261d81c7`. Continúa C-AP6. [Galería en Blender de los 18 linajes](lineages_c/habitantes.jpg).

## Apariencia e identidad

- Los habitantes ambientales usan pares con un modelo femenino y otro masculino en orden variable. La asignación depende de la semilla y el ordinal. En el Refugio la ropa se elige por acto y barrio, separada del movimiento. En los 25 pueblos se conserva la semilla de la zona. En ambos casos el resultado se puede reconstruir al volver.
- Los 100 contactos tienen una variante explícita por zona y posición del diálogo en `CivilianKit.LOCALS`. Las cuatro letras corresponden a los tres contactos de la plaza y al del taller. Se mantienen linaje, paleta, posición e identificadores. Hay 55 variantes femeninas y 45 masculinas. Cuando el nombre o la profesión son ambiguos la elección visual queda propuesta para revisión de A. Revisar la tabla al reordenar diálogos.
- Los 22 perfiles fijos de `Roster.FIXED` mantienen su vestuario y tintes. Elira, Naelia, Brena, Neris y Mera reciben la variante femenina por ID según el catálogo de personajes. Se conserva el montaje previo de estos retratos en 3D, sin introducir encuentros ni alterar su presencia en la historia. Los vendedores no pasan por el sorteo de vecinos.
- Los 105 pedidos y los ocho interlocutores de fogata usan el oficio escrito en el catálogo de caminos. Al renombrar oficios revisar `WOMEN` en `roadside_c/encounters.gd`. Los rescates sin nombre toman su variante del perfil generado. Se mantiene el flujo de números aleatorios de eventos.
- Las variantes civiles usan las caras, cortes de pelo y prendas base de C-AP2/4. Los atuendos especiales del jugador siguen en el editor. Las 15 piezas adicionales incluyen chaquetas, mangas, faldones de trabajo y armadura, herramientas y barril. La biblioteca civil suma 6.274 triángulos entre todas las piezas. Se mantiene la tira de 16 colores y la estructura de articulaciones. Si falta una pieza requerida se usa el modelo base completo.
- No se amplía el perfil de 16 campos ni se escriben datos en guardados o red. Se conservan las escalas de los linajes y las restricciones de los Tharun. La galería usa alturas normalizadas y conjuntos de demostración para comparar formas en reposo.

## Validación en Cloud

Desde godot-prototype, con Python y Blender ya instalados. Pasaron las 11 invocaciones de comprobación de Python. La primera ejecución de hero_motion sin la ruta de distribución se interrumpió por la ausencia de warrior_reference.glb en la rama fuente. La repetición usó el recurso de 154A.1 junto con los otros seis modelos publicados.

    python3 -B tools/towns_c/civilian_attire.py
    blender -b -t 5 --python-exit-code 1 -P tools/lineages_c/heroine_gallery.py -- --residents
    for t in town_models town_paths refuge_wards encargo_villages encargo_districts encargo_lineages encargo_playable hero_wardrobe roadside_checks c_ap7_citizens
    do
        python3 -B "tests/integration_qa_v2/$t.py" || exit 1
    done
    stage=$(mktemp -d)
    git -C .. archive ed2fb02caa38b013339bedaa8662eb0c261d81c7 assets/models/warrior_reference.glb 'assets/edran_creatures/class-*.gltf' | tar -x -C "$stage"
    python3 -B tests/integration_qa_v2/hero_motion.py "$stage"

Se verificaron la reconstrucción exacta del GLB, normales, UV y 60.480 combinaciones de referencias (18 linajes × 2 variantes × 7 prendas × 6 faldones × 4 mangas × 10 accesorios). El nuevo script ejecuta también c_ap2_meshes. Las regresiones revisaron datos de 25 pueblos, 174 casas, 25 talleres, 19 vecinos del Refugio, 105 pedidos y 8 diálogos neutrales. Blender produjo 36 ejemplos. Las comprobaciones estáticas no validan la ejecución del juego ni las intersecciones durante el movimiento.

## Entrega a A para PC

Incluir en el montaje y el PCK `scripts/towns_c/civilian_kit.gd`, `assets/edran_towns_c/civilian_attire.glb` y la biblioteca existente `assets/edran_lineages_c/heroines.glb`. Verificar la importación y ejecutar en el proyecto ensamblado. Godot queda pendiente por indicación del propietario.

    for t in c_ap7_citizens living_towns encargo_lineages encargo_villages roadside c_ap5_attire
    do
        godot --headless --path . --script "res://tests/integration_qa_v2/$t.gd" || exit 1
    done

Volver dos veces al mismo barrio y al mismo pueblo. Comparar rasgos y tintes con movimiento distinto. Probar otra semilla, revisar que los cuatro interlocutores permanezcan y que cambien los paseantes. Comprobar que Garo conserve escala y vara, que las colas no atraviesen las mochilas y que las pezuñas apoyen al caminar. Hablar con un vendedor, una pareja de fogata y un contacto de camino. Medir la primera carga de las bibliotecas compartidas y comprobar animaciones y diálogos en Windows. No se modificaron las rutas de publicación.
