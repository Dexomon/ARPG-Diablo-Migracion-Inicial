# GODOT-014D · Texturas del mundo
Base exacta #135 26c44cd1a31500295dcffd75fa1a15e46df1e366, árbol 9ea12dae82d0b2ab4049fd7432ab8e70b9e458ba. Orden playtest puntos 8; rama feat/godot-014d-world-textures contra feat/godot-013d-equipment-preview.
## Entrega
15 PNG RGB 256×256 originales (351175 bytes), paleta fantasía oscura Edran basada en biomas ya definidos; corteza con fibras, hojas opacas con nervaduras, sillares, tablas veteadas, pizarra, revoco, suelos forest/ash/frost/citadel/abyss y variantes piedra ash/frost/citadel/abyss. Ruido periódico, bordes opuestos iguales, geometría/patrones originales; generador Python stdlib determinista, manifest SHA256 y parámetros. Revisadas láminas 2×2 offline con imagen real; no material externo. No normal maps/alpha/LOD geométrico, no afirmar fotorealismo. Mipmaps y material plano por decisión del consumidor. API WORLD_TEXTURE_API y escena QA; no se editan mapas B ni modelos, runtime o equipo previo.
## QA
Godot 4.7.2 Linux headless, copia aislada de dependencias del padre con project.godot local no publicado. Sin errores de importación.
```sh
python tools/world_texture_presentation/generate_textures.py
python tools/world_texture_presentation/verify_textures.py
godot --headless --editor --import --quit
godot --headless -s tests/world_texture_presentation/test_world_materials.gd
godot --headless --resolution 960x540 --quit-after 20 res://scenes/qa/world_texture_demo.tscn
```
- 138/138 Python: exactitud de IDs, CRC, hash, dimensiones/contraste, bordes x/y, bytes y metadatos reproducibles.
- 8253/8253 Godot: 35 combinaciones, 15 recursos importados con mipmaps, 7680 pares píxel de borde exactos, UV, repetición/LOD, caps, invalid IDs/span, UI y teardown tres tamaños. 3 escenas 960×540, 1280×720, 1920×1080 exit 0.
- 11/11 fallback: copia descartable sin forest_ground.png ni .godot/import, reimportar y ejecutar test_missing_texture.gd. Color propio, otro bioma sí carga, demo sigue usable. Total 8402/8402.
- CPU headless 17.010 ms (carga/materiales + assertions de toda batería previa a demo; no tiempo de frame), memoria estática al terminar 26.55 MB. Presupuesto de texels RGBA+mips ≈5 MiB (teórico). Sin GPU/display físico, no aceptación visual Windows; A debe validar iluminación, escala UV, tiling percibido y coste en mapa real.
