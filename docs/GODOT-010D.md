# GODOT-010D · Salón del Juramento
Base #122 790eebd81f22fdb737a672133f304efde3a26b16, referencia #123 sólo lectura. A conserva router/perfiles; C portada. Escena instanciable + vista de lista, modelo revisionado fail-closed, selección por clic en cuerpo/pedestal, teclado/ratón, paginado y CTA; sala ceremonial original de piedra/bronce, pilares, estandarte SVG propio dibujado por D, iluminación cálida/fría sin sombras dinámicas, geometría procedural Godot sin arte ajeno. Se reutilizan exactamente los siete class-*.gltf y retratos/emblemas 008D; los GLTF son modelos de colección provisionales, no armaduras nuevas. Se normalizan en metros mediante AABB de mallas (frente +X girado a +Z), no se altera su recurso Animation. Idle real (loop por signal), nunca ataque. Si el GLTF/clip es inválido se muestra retrato. Cámara ortográfica de cuerpo entero, acercamiento discreto, reducido pausa idle/encuadre inmediato.
## QA reproducible
Godot 4.7.2 Linux headless, proyecto aislado con recursos y scripts #122 verificados por Git blob; project.godot mínimo sólo local compatibility, no checkout completo autenticado. Import sin ERROR. Comandos desde godot-prototype:
```sh
godot --headless --editor --import --quit
godot --headless -s tests/character_lobby/test_lobby.gd
godot --headless -s tests/class_presentation/test_class_presentation.gd
godot --headless -s tests/ui_feedback_view/test_ui_feedback.gd
godot --headless --resolution 960x540 --quit-after 20 res://scenes/qa/character_lobby_demo.tscn
godot --headless --resolution 1280x720 --quit-after 20 res://scenes/qa/character_lobby_demo.tscn
```
411/411 controles 3 resoluciones, 240/240 catálogo (35 clips), 1248/1248 feedback. Fallback real de modelo 7/7: en copia descartable omití únicamente assets/edran_creatures/class-monje.gltf y .godot/imports previos, reimportá, ejecutá `godot --headless -s tests/character_lobby/test_missing_model.gd`; no eliminar en repo. Ambas demos exit 0. Total 1906/1906. Selección por hit proyectado, botones reales, 12 IDs (dos de misma clase), blocked/unavailable, empty, invalid revision y rutas, copia, pending, error, Escape, cleanup tras alternar/ocultar/destruir; CTA dentro del viewport 960×540, 1280×720, también 1920×1080; AABB proyectado dentro del viewport de todos los ocupados. Fixture explícito, no genera perfiles. Driver dummy, sound section contabilizado, no escucha física.
| Resolución | Cuerpo Guerrero px (proyección inicial) | Construcción + 3 frames headless | Nodos totales | Memoria estática proceso Godot |
|---|---:|---:|---:|---:|
| 960×540 | 93 | 29.711 ms | 631 | 35,010,473 B |
| 1280×720 | 141 | 27.618 ms | 631 | 35,351,145 B |
| 1920×1080 | 236 | 27.191 ms | 631 | 35,351,797 B |
Medición puntual CPU (no FPS, presupuesto GPU, ni pico de memoria nativa/VRAM); prueba de nodos vuelve al baseline tras liberar. A 960×540 sala llena muestra cuerpos pequeños; lista/retrato conserva lectura y 011D tendrá protagonista ampliado. No hay display/GPU usable en entorno, captura/render y validación Windows/audición no realizadas. A debe validar escala, cámara, clic, foco y estética en hardware, conectar roster real y caps/feedback compartido. Ver CHARACTER_LOBBY_VIEW_API. Sin guardados, escenas runtime, export/play/godot ni merge.
