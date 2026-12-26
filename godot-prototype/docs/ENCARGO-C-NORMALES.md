# Relieve del mundo de Edran

Rama `feat/edran-c-normales` sobre #564 (`e23c156e`). El mapa de normales desvía la dirección de la superficie que se usa para calcular la iluminación de cada píxel. El contorno de la malla y la colisión permanecen iguales.

## Alcance

- Quince mapas RGB8 de 512 × 512 en `assets/edran_world_textures/normals/`. Comparten semilla, motivos y escala métrica con las texturas de color. El generador toma las alturas antes de cuantizar, sustituye brillos pintados por biseles en juntas y usa Sobel con vecinos periódicos. Convención OpenGL (+Y hacia arriba).
- `world_materials.gd` reutiliza cada mapa, genera niveles de detalle con renormalización si faltan y conserva la alternativa de color ante un recurso ausente. El modo plano queda sin normales.
- `normal_projection.gdshaderinc` combina las tres proyecciones en espacio mundial para geometría estática. Lee RG y proyecta el relieve en el plano tangente. Se aplica a vegetación, rocas, edificios y al material alternativo de suelo y muros de `world_detail`. Los paisajes con su propio terreno PBR mantienen el tratamiento de #563.
- `architecture.gd` y su shader conservan el pigmento de vértices. Los 25 pueblos seleccionan piedra, madera, teja o acabado plano por instancia dentro del lote existente. Las casas del Refugio usan pendiente y altura para distinguir la cubierta en una misma malla. El mobiliario y la obra de los cuatro interiores se eligen por nombre. La transparencia temporal de cámara sigue teniendo prioridad sobre el acabado de superficie.

## Verificación desde godot-prototype

```sh
python3 -B tools/world_texture_presentation/verify_textures.py
python3 -B tests/integration_qa_v2/world_normals.py --rebuild
python3 -B tools/world_texture_presentation/check_projection.py
# En el paquete de prueba ensamblado
for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done
```

Se obtuvieron 138/138 comprobaciones de color, 15/15 archivos de normales regenerados idénticos, 3.932.160 vectores dentro del margen RGB8 y 42/42 scripts Python de integración. La sonda opcional de Chromium con Playwright y WebGL2 traduce los tres programas a GLSL ES. Pasaron 30 casos de objetos, 10 de terreno y 60 de arquitectura con piedra real, caras sintéticas, vista identidad y relieve activado y desactivado.

## Revisión de A y Dexo pendiente

No se ejecutó Godot ni se midió rendimiento en dispositivos. Conservar el include y la subcarpeta de normales al ensamblar. Tras importar el proyecto correr `godot --headless --path . --script res://tests/world_texture_presentation/test_world_materials.gd`. Revisar compilación nativa, iluminación rasante sobre troncos y juntas, tejados inclinados, puertas y bancos. Pasar detrás de una casa, comprobar el desvanecimiento y la recuperación del relieve. Recorrer un pueblo por acto y comprobar que los acentos y ventanas permanecen lisos. Revisar aliasing al alejar la cámara y cambios de plano en cubiertas mixtas. La prueba WebGL no cubre el importador, el compilador de Godot ni el resultado final de iluminación.
