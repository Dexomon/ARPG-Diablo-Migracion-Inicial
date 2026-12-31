# C-AP5 · Arena y Solsticio

Revisión sobre #593. [Galería de las siete clases en Blender](lineages_c/atuendos.jpg). Estilos cosméticos para personajes adultos, sin clasificación de edad oficial.

En el salón, ir a **Crear → Personalizar → Estilo** o **Apariencia → Estilo**. Clásico mantiene la prenda y el aspecto habitual de la armadura. Arena lleva un arnés sobre cuero y Solsticio lleva bandas sobre tela con bufanda lateral. Ambos dejan los brazos y parte de la cintura al aire, con torso más ancho y brazos más musculosos en los héroes y un corte entallado en las heroínas. La complexión sigue siendo ajustable. Cada clase tiene sus propios adornos. Las piezas están cerradas en el pecho, con pantalón o faldón y las extremidades de la biblioteca anterior.

La coraza equipa hombreras y el amuleto cambia el broche. El resto de las ranuras conserva el comportamiento habitual. Elegir un estilo especial desactiva temporalmente el selector de prenda superior clásica. Volver a Clásico recupera su valor. Restaurar vuelve al aspecto clásico de la clase y linaje. La misma instancia de HeroDoll actualiza la vista previa y el modelo en partida. No se cambia ningún dato de combate, inventario, movimiento ni red.

## Contrato local propuesto para A

Se mantienen los contratos estrictos v1, v2 y v3. Solo al optar por estos atuendos se guarda edran-look-4, equivalente a edran-look-3 con el campo adicional attire de tipo cadena, limitado a arena o sun. Sin campo de atuendo, la presentación es clásica. Volver a Clásico desde v4 genera v3 sin ese campo. La apertura del editor no migra archivos. No se transmite el estilo por la conexión. Integrar tras C-AP1–4 y revisar el nuevo formato con A antes de distribuir. Las versiones previas desconocen v4 y podrían recuperar un punto anterior. Hacer una copia antes de probar y evitar volver atrás sobre el mismo directorio.

El recurso propio assets/edran_lineages_c/battle_attire.glb se carga una vez cuando se usa un atuendo especial. El modelo clásico ya vestido queda intacto si falta una malla necesaria. El generador original reutiliza las 16 columnas de color, los pivotes y las bibliotecas de geometría del proyecto. Contiene 50 mallas y 24.460 triángulos en total, compartidos entre los 18 linajes. En cada modelo se sustituyen cuatro familias de piezas. La lámina compara los modelos humanos sin armas ni coraza en iluminación de estudio.

## Reproducción

Desde godot-prototype, ejecutado en Cloud sin instalar dependencias.

    python3 -B tools/lineages_c/battle_attire.py
    blender -b -t 5 --python-exit-code 1 -P tools/lineages_c/heroine_gallery.py -- --attire
    python3 -B tests/integration_qa_v2/c_ap2_meshes.py
    python3 -B tests/integration_qa_v2/hero_wardrobe.py
    python3 -B tests/integration_qa_v2/encargo_playable.py
    python3 -B tests/integration_qa_v2/encargo_lineages.py

Pasaron los cuatro scripts de Python. Se verificó que el generador reconstruye el GLB byte a byte, las normales, los UV y referencias de 64.512 combinaciones (7 clases × 18 linajes × 2 sexos × 2 estilos × 64 configuraciones de equipo × 2 estados de casco). Es cobertura de datos. La revisión en Blender cubrió 28 combinaciones humanas.

Queda pendiente con A en el montaje Godot para PC.

    godot --headless --path . --script res://tests/integration_qa_v2/c_ap5_attire.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c_ap1_appearance.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c_ap3_lineage_qa.gd

Probar dos perfiles descartables de la misma clase. Cancelar el primero y aplicar el segundo. Cerrar, reabrir, verificar apariencia, equipar y quitar coraza, casco y amuleto, alternar ambos estilos y volver a Clásico. Comprobar manos con arco, armas dobles, capas, astas y colas al correr y esquivar. Comprobar en Windows el recurso dentro del PCK, coste de carga y modo de reserva sin el GLB. No se ejecutó el motor en esta entrega.

La ampliación [C-AP6](C-AP6.md) agrega Víspera y documenta el nuevo recuento de mallas y la compatibilidad del selector.
