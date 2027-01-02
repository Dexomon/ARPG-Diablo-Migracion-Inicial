# GODOT-136C · Inspección de criaturas en el Códice

Segundo bloque sobre #611, 044e8a54. Abrí B, elegí Bestiario y una criatura descubierta. El botón «Inspeccionar modelo de campo» usa la versión detallada del registro de presentación. Podés arrastrar para girar, cambiar la distancia con la rueda o los botones, seleccionar una animación, pausarla y recorrerla con el deslizador. Los botones también permiten girar sin arrastrar.

La primera vista mantiene las 21 asociaciones estáticas de AssetCatalog y la indicación de ausencia en las otras 58 fichas. El segundo modo consulta CreaturePresentation y Bestiary.resolve para las 79 variantes y carga únicamente GLB locales de edran_bestiary_c. Si falla vuelve a la vista anterior con un aviso. No se han añadido ni copiado recursos artísticos. Se muestran las pistas originales disponibles, sin los ajustes de tiempo de los ataques de campo, sus partículas ni la lógica de daño.

## Integración

- Collection valida el proveedor, exige el ID en unlocked y oculta el visor al cambiar de selección o filtro, invalidar el proveedor o cerrar. El registro se instancia bajo demanda.
- ModelPreview conserva un solo SubViewport y una cámara ortográfica. La cámara gira en torno al centro de los límites combinados de las mallas. El zoom queda entre 0,7 y 2. Cambiar de modelo libera el anterior y las referencias de pose.
- c136_pose_view controla solo el reproductor de la copia. Al cambiar de pista repone las transformaciones originales para que la caída no altere la marcha. El reloj del visor se detiene al pausar la animación. No modifica la pausa global ni los recursos de animación compartidos.

## Validación sin motor

Desde godot-prototype pasaron siete scripts Python y tres de Node.

    for t in c136_pose_view c136_field_index enemy_attacks enemy_grounding campaign_field_guide campaign_cast_bar obsidian_menus; do python3 -B tests/integration_qa_v2/$t.py || exit 1; done
    for t in collection_core/source_oracle encounter_ecology_v2/ecology_oracle presentation_v2/creature_motion/source_oracle; do node tests/$t.mjs || exit 1; done

Se inspeccionaron la cabecera, nombres, canales y tiempos declarados en los GLB de detalle alto. Las 79 entradas apuntan a 31 recursos distintos, con 137 clips y 906 canales. Los 31 tienen reposo, marcha, ataque y caída. Doce tienen impacto y uno tiene esquiva. Los oráculos de movimiento y ecología dieron 444 y 7.101 comprobaciones respectivamente. La prueba de menús pasa en 157A.1.

## Pendiente con A en PC

    godot --headless --path . --script res://tests/collection_view/collection_smoke.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c136_field_index.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c136_pose_view.gd

Los archivos fuente no prueban la importación, los nombres finales de pista ni el encuadre. Verificar en el montaje que el manifiesto incluye los nuevos scripts. Probar en 960×540, 1280×720 y 1920×1080. Abrir con el mundo en pausa, alternar animaciones de caída y ataque, acercar y alejar, recorrer fichas enlazadas, cerrar y cambiar de personaje. Confirmar que no quedan modelos o controles de la ficha anterior, que no se mueve la cámara del mundo y que la simulación no se reanuda al pulsar Reproducir.
