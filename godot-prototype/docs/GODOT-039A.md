# GODOT-039A — ilustraciones de inventario (07/12/2026)
Base 038A #118 `31e1cb9e8231e994956ea7ef7d500f2c616d0c7b`. Arte original vectorial de Edran, sin imágenes ajenas. No cambia loot, balance, cantidad de drops, inventario, equipamiento, costes, armas físicas, mapas, guardados ni contratos del núcleo.

![Muestra renderizada por Godot](images/GODOT-039A-item-art.jpg)

## 160 ilustraciones originales (SVG, 128×128)
- 17 bases exactas del catálogo: 11 armas, casco, coraza, guantes, botas, anillo, amuleto.
- 40 variantes de identidad única: las 21 identidades reales, cruzadas sólo con las bases de equipo permitidas por su ranura/clase. Una identidad de arma puede aparecer en distintas bases, por ejemplo Filo del Umbral también conserva la forma real del arco. No genera una nueva base de equipo.
- 60 piezas de 10 conjuntos (6 ranuras por set): paleta, material y emblema del conjunto correspondiente.
- 12 gemas (6 ordinarias + 6 legendarias); el rango no cambia el tipo de gema.
- 10 recursos: monedas, polvo, metal, esencia, fragmentos, 4 catalizadores y poción.
- 21 sellos de poderes del Cubo, separados de sus piezas de equipo.
- 160/160 imágenes únicas por hash del raster importado en Godot. Materiales con gradientes, reflejos, sombras y perfiles reconocibles. Fuente reproducible: `python3 tools/item_art/generate.py` en proyecto ensamblado con catálogo Loot. Manifest de arte con SHA-256 por SVG. No necesita Python para jugar.

## Integración
- I: imagen grande en mochila/equipo y vista de pieza seleccionada 64×64; ranuras vacías conservan contorno. El borde comunica rareza real, ancestral/primordial y set; los nombres de identidad aprobados aparecen en las fichas, búsquedas y tooltips. Los objetos procedurales que comparten base e identidad comparten arte; sus estadísticas, nombre y rareza se siguen leyendo del objeto real. No se crean imágenes por semilla.
- T: lista de piezas con imágenes, gemas sueltas y engarzadas, saldos con ilustraciones y tooltip de etiqueta/cantidad. Cuatro catalizadores reflejan saldo real, no habilitan operaciones nuevas.
- C: imágenes de piezas y sellos de los poderes. Q: imagen de poción. Botín físico: Sprite3D billboard del objeto sobre el marcador existente, no altera colisión o contacto ni la autoridad.
- API de presentación: `scripts/ui/item_symbols.gd`, item_icon(item, identity), gem_icon(gem), resource_icon(key), power_icon(key), item_title(item,identity,base_name). Identidad obtenida de WorkshopAuthority.identity (verificada). Caché compartida acotada a las imágenes importadas; no un recurso por item ID. Unknown IDs devuelven fallback/null, no buscan rutas arbitrarias. Se conserva icon(slot,base_id).
- D puede usar esta API para presentación; C en futuro alijo/presets debe tomar la misma identidad validada, sin copiar iconos o inventar propiedades. Tareas de B/C/D y mapas no se tocaron.

## Pruebas ejecutadas
Godot 4.7.2 Linux headless. Importación de 160 SVG sin errores, revisión de muestra rasterizada, 2524/2524 comprobaciones en 22 suites.
- ITEM_ART 796: cobertura exacta de los catálogos, SHA de 160 SVG, raster 128×128 distinto, reutilización y fallback; objetos únicos/set generados de verdad por Loot y validados por autoridad, búsqueda y selección, render de inventario, taller, gemas, catalizadores, Cubo, HUD, Sprite3D, dimensiones 960×540 / 1280×720 y no mutación.
- UX_IDENTITY_PROMPT 389; UX_NAVIGATION 42; START_MENU 26; START_MENU_SAVE 9; CHARACTER_VIEWS 19; PASSIVE_GAMEPLAY 44; UX_ADMIN 49; SKILL_GAMEPLAY 94; SECONDARY_MENUS 157; COMBAT_UI 24; REFUGE_EQUIPMENT 27; REGION_GAMEPLAY 45; ENCOUNTER_GAMEPLAY 36; ELITE_GAMEPLAY 79; COLLECTION_VIEW 443; CAMPAIGN_VIEW 45; AUDIOVISUAL_GAMEPLAY 48; WORKSHOP_SMOKE 39; INVENTORY_SMOKE 30; RESONANCE_GAMEPLAY 46; LOOT_INTEGRATION 37.
- Suites antiguas inventory/workshop/loot integration requieren modo de entrenamiento legacy, no el modo calibrado de distribución por defecto. Primera invocación incorrecta 29/30, 38/39 y 33/37; repetición correcta con `--demo` para inventory, `--training --loot2` para workshop/loot, 30/30, 39/39 y 37/37. No modificación de dichas suites. Todas en XDG aislado; pruebas de guardado con argumentos específicos.
- Reproducir: `godot --headless --path . --script tests/ui/item_art_smoke.gd -- --no-save` después de importar con Godot.
- No verificado en ventana Windows/GPU física, PCK/export ni arte 3D en el cuerpo del personaje. Las ilustraciones son 2D del inventario/loot. El usuario no necesita empezar una partida nueva.

