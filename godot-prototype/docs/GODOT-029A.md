# GODOT-029A — mapa detallado, modelos de origen y verificación global (05/12/2026 ART)

Base #81 016f83c9a90836970f5e8d0cbf23259c6376eceb; no se mezclaron tareas concurrentes B/C. Se conserva la escala de 35 mapas (9 m campos, 6 m secundarios), grafo, perfiles, layout, recompensa y checkpoint v3.

## Cambios jugables
- Senderos continuos calculados a partir del terreno procedural canónico: árbol BFS desde la entrada, todos los gates alcanzables. Shader de terreno por bioma con ruido en espacio mundial, variación de suelo, estratos y senderos naturales con máscara de aristas; minimapa dibuja los caminos sólo cuando se exploran. No altera walkability ni dibuja un camino hacia una zona inexistente.
- 11 mallas estáticas originales producidas en Blender Python mediante lofts curvos, anillos de secciones irregulares, raíces/ramas, caras de hojas plegadas, estratos, cristales, ruinas con dovelas y mampostería, vigas, ventanas y tejas. 22.082 triángulos entre las 11 mallas, no cada instancia. Color de vértice, sin assets de otra franquicia. Dos modelos por bioma; casa y roble en Refugio. Lotes independientes de 12x12 celdas, rotaciones/escalas deterministas, formas originales (no pilas de primitivas de Godot). Decoración visual sólo sólida o pequeña fuera de caminos/gates/spawns.
- Gólem de hielo: nuevo modelo explícito para frost-golem, esculpido por secciones anatómicas, crestas, vetas, mano y rostro; 2.814 triángulos, 11 huesos y 5 clips idle/walk/attack/defeat/dodge importados; no cambiar balance ni hitbox. Aún estilo low-poly estilizado, no realismo AAA. Otros personajes conservan modelos previos. Códice B todavía no conectado y mantiene referencia artística previa. Animaciones básicas no motion capture.
- Arte estático de reserva si faltan GLB. Las nuevas mallas se entregan listas para importar, sin Blender instalado en PC. Los scripts generadores y de preview se incluyen también.

## Previsualización de los modelos (renders Blender, no capturas del juego)
![Mallas de los 5 biomas y Refugio](images/GODOT-029A-world-kit.jpg)
![Gólem de hielo articulado](images/GODOT-029A-frost-guardian.jpg)

## QA real
- Godot 4.7.2 Linux headless, import completo sin errores de script; 161/161 .gd de scripts/balance/loot con --check-only (antes del selector artístico menor, recomprobado éste por integración).
- 69/69 suites con modos correctos y archivos de oráculo externos en copia aislada, +11/11 guardian = 70 suites exitosas. No se ejecutaron demos visuales ni reportes no-aserción.
- 45.419/45.419 world-detail: 70 layouts (35x2 semillas), 4.215 celdas de caminos y 26.190 colocaciones en todas las muestras, 11 mallas, 22.082 triángulos, 12 objetos detallados en Refugio.
- 11/11 guardian (huesos, animaciones, variación de pose real, perfil/hitbox sin cambios).
- Regresiones tras integrar guardian: 45/45 región; 159/159 35 regiones; 36/36 encuentro; 24/24 combate UI. 5 actos generan y conservan entradas/niebla/grupos.
- [Auditoría general](GODOT-029A-AUDIT.md) y matriz de migración actualizada. Headless no compila con GPU real ni mide FPS/estética in situ; Blender sí renderizó assets. Verificar sombras, cámara, shader y escala en Windows; no prometer mapa con relieve físico ni streaming.
- [Contrato](../contracts/WORLD_DETAIL_API.md). C 029C–032C y B 029B–031B activos en coordinación. Próximo A: campaña, interacción de sitios, eventos reales, modelos adicionales y refinamiento artístico cuando se pueda probar con GPU.
