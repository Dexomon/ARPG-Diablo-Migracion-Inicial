# GODOT-136C · Códice de campaña

Fuente 157A.1, 5fccf88b. El manifiesto de play/godot y el archivo de vista se contrastaron con la fuente. Bloque de lectura de campaña, sin cambios en las reglas de colección, mapa o perfiles.

## Cómo usarlo

- Abrí B y elegí Bestiario. Filtrá por acto, golpe cercano, barrido, disparo, área o guardián. La búsqueda acepta «area» y «área», nombres y texto táctico. Restablecer limpia los criterios de la categoría actual.
- Elegí una criatura derrotada. La ficha muestra acto, respuesta al ataque, alcance, tiempos y tipo de daño. Para los guardianes se describen los cambios de fase.
- Elegí un hábitat posible ya visitado y pulsá Ver ficha. Desde Descubrimientos podés consultar conexiones conocidas y criaturas compatibles. Volver a la ficha anterior conserva la lista y los filtros. El historial local se limita a 32 pasos y se descarta al cerrar o cambiar la lista.
- Las conexiones son de consulta. No autorizan el viaje ni señalan enemigos que estén vivos en el mapa. La colección registra bajas por variante, sin su ubicación individual. Sus pruebas de visita y baja pueden ser independientes.

## Autoridad y límites

CollectionSession entrega datos a la vista ya existente. Tras validar, c136_field_index.gd indexa exclusivamente las entradas incluidas en unlocked. Los filtros específicos omiten entradas anónimas. El listado general conserva sus marcadores ocultos. Solo se vinculan extremos desbloqueados. WorldCatalog aporta vecinos y nombres de pantalla. CreatureCatalog declara las familias por zona y CampaignFieldGuide comparte el cálculo del aviso con J. No hay lectura por fotograma ni asignación de premios.

Se mantienen los 153 registros del catálogo. Las 79 variantes representan 22 familias ordinarias y cinco guardianes repartidos entre los actos. No se han creado 15 bajas de vigías independientes. El registro actual no las distingue de forma autorizada. La vista incluye 35 regiones, el Refugio y cuatro interiores. Los pueblos no se convierten en nuevos destinos. Sigue pendiente la revisión del teletransportador de 136C.

## Evidencia

Desde godot-prototype pasaron las tres referencias Python y los dos oráculos de Node.

    for t in c136_field_index campaign_field_guide obsidian_menus; do python3 -B tests/integration_qa_v2/$t.py || exit 1; done
    node tests/collection_core/source_oracle.mjs
    node tests/encounter_ecology_v2/ecology_oracle.mjs

La referencia independiente cruza 79 variantes con 40 lugares y cuatro combinaciones de visibilidad, 12.640 casos y 230 asociaciones de hábitat posibles. La guía cubre 1.600 rutas. El control de menús de 157A.1 pasa. La colección conserva los 15 títulos de página y seis IDs originales. Ecología produjo 7.101 comprobaciones y 500 grupos. Estos conteos no miden el funcionamiento del motor.

Pendiente en Godot con A.

    godot --headless --path . --script res://tests/collection_core/collection_smoke.gd
    godot --headless --path . --script res://tests/collection_view/collection_smoke.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c136_field_index.gd

Probar B a 960×540, 1280×720 y 1920×1080. Con la misma partida, alternar Todos y Sin descubrir, buscar un nombre aún oculto, consultar dos fichas enlazadas y volver con teclado y mando. Comprobar desplazamiento, foco y que al cambiar de personaje desaparecen los datos anteriores.
