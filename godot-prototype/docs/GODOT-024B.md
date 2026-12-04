# GODOT-024B — World presentation view
Base exacta #74 74a20311d8e789797ec6d8fd69da4629a060e335.
Se conecta 020B a Node3D real, manteniendo WORLD/REGION y archivos A intactos.
Geometría original procedural low poly: raíces/ramas, vegetación baja,
rocas facetadas, montículos, cristales/cenizas, fragmentos/columnas, tela,
antorchas y aros de orientación. Las cinco paletas BIO se conservan.
El aspecto concreto de las mallas, escalas, posición no-gate de POI y niebla
son adaptación artística candidata, no geometría del navegador. Nada externo.
Batches MultiMesh transparentes al gameplay, sin cuerpos, triggers ni navmesh.
Se omiten decorados cercanos al spawn/entrada/puerta y las referencias que no
tengan celda amplia. Las salidas siguen siendo las de A. No instala audio.
A es dueño del terreno físico, cámara, luz global y visibilidad en combate;
si falta presentación se consulta catálogo; layout inválido no se construye.

## Pruebas
Godot 4.7.2 Linux headless en copia aislada:
`godot --headless --path godot-prototype --script tests/world_presentation_view/view_smoke.gd`
85446/85446 comprobaciones, 35 regiones × 3 semillas, cinco paletas, build,
determinismo, clear/rebuild, caps, celdas válidas y distancias, mallas reales,
ausencia física y copia/errores atómicos. Demo independiente:
`godot --path godot-prototype tests/world_presentation_view/demo.tscn`.
No certificación visual Windows; no integración a gameplay. No modificar
ensamblador ni proyectos de A. Ver WORLD_PRESENTATION_VIEW_API.
