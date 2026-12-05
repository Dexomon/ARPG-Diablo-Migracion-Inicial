# GODOT-031B — Set visual de entradas interiores y mazmorras

15 variantes originales realizadas con primitivas low-poly y materiales reutilizados por instancia; cave, mine, house, basement, ruins, lair, field, hub e interior. Seis variantes específicas de bioma: raíces, riel de ceniza, hielo, cubierta nevada, remanente de ciudadela y colmillos de obsidiana. La elección obedece al tipo del destino canónico y al bioma local, con fallback documentado para zonas seguras. No se modifica mapa ni puertas. Todos los visuales dejan el centro de llegada libre: dos laterales, sin arco/techo central, sin tapar el suelo, sin colisión ni input. Estado visible por texto y color (cerrado/insuficiente/accesible), únicamente proyectado por A, sin inventar llaves.

## Demo y validación
- Demo independiente: abrir `tests/interior_entrance_view/demo.tscn` y ejecutar escena (F6), o `godot --path godot-prototype res://tests/interior_entrance_view/demo.tscn`. Muestrario de 15 variantes, estados alternados y etiquetas de variante. Sin cambiar project.godot.
- `godot --headless --path godot-prototype --script tests/interior_entrance_view/entrance_smoke.gd`: **14792/14792** en Godot 4.7.2. 35 regiones, 40 zonas incluyendo refugio e interiores, 86 gates dirigidos, 15 variantes efectivamente seleccionadas, tile_size 3/6/9. Comprobación de bounds de mallas, corredor libre, altura, ubicación respecto de origen, estado, identidad, rechazo adulterado, copias, reconstrucción/teardown y recursos propios sin física.
- Demo headless: se verifica carga y ejecución, no píxeles. Integrador deberá revisar composición visual junto a la cámara/escenas reales.
- Sólo archivos B, sin merge ni instalador. Contract INTERIOR_ENTRANCE_VIEW_API describe cómo integrar sin adquirir autoridad de viaje.
