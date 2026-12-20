# 149B · Hielo

`res://scripts/world_v2/dungeon_layout_act3/ice.gd` implementa las tres firmas y garantías de [148B](GODOT-148B.md) para `dungeon-variant/2/{crypt,ruins,caverns}`, versión edran-ice-galleries-1.

El campo shortcut es {} si no hay opción segura. En otro caso contiene rooms (dos identificadores de salas intermedias ya enlazadas), from y to (puntos del piso), cells (hielo abierto entre ambos) y savedSteps (diferencia positiva de pasos ortogonales entre las bocas). Se toma la primera línea válida en orden de salas y coordenada. Nunca hay más de una por mapa. No hay enlaces con terceros, salas de inicio o de jefe. La vuelta se calcula tras abrir el paso. Los guardianes conservan sus celdas y presupuesto de origen. Solo previsualización.
