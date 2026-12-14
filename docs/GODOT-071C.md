# GODOT-071C · Arsenal de Edran

Entrega de arte sobre #400. Tres siluetas propias por cada una de las once entradas de `scripts/items/catalog.gd`. Alba, Marea y Eclipse son aspectos visuales. Conservan las restricciones y estadísticas del objeto. La siguiente entrega conecta los modelos al personaje.

![Galería renderizada en Blender, cada pieza escalada para su celda](arsenal_c/galeria.jpg)

## Reproducción

Desde la carpeta que contiene `tools/arsenal_c/` ejecutar

```sh
python3 -B tools/arsenal_c/generate.py
python3 tests/integration_qa_v2/arsenal_models.py
blender -b -t 4 --factory-startup --python-exit-code 1 --python tools/arsenal_c/gallery.py
```

Cada GLB es autocontenido, con origen en la mano, eje longitudinal +Y, frente +Z y superficies PBR. El generador sólo necesita la biblioteca estándar de Python. La galería usa Blender 4.3.2 con Cycles y escala cada modelo por separado.

Se regeneraron y validaron 33 de 33 archivos con geometría distinta, entre 176 y 824 triángulos por modelo, límites, normales, orientación y posiciones finitas. Blender importó los 33 y produjo la galería. El primer intento de render falló por falta de OpenImageDenoise en esta instalación. La receta publicada funciona sin él. No se ejecutó Godot por indicación del propietario. Importación de Godot, visibilidad a distancia y poses quedan para A y Dexo. Sin cambios en el inventario, la simulación ni los modelos previos.
