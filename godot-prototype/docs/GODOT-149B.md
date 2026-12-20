# 149B por C · Hielo y atajos opcionales

Sobre #528. La espina, la grieta doble y el lago fracturado aprovechan huecos de paredes distintas. En el hielo entre dos salas que ya se comunican por un pasillo, una segunda brecha puede ahorrar un rodeo. No se autoriza atravesar un bloqueo del juego. No activar en DungeonRun.

Ejecutado `python3 -B tests/world_v2/dungeon_layout_act3/oracle.py`. Modelo Python, 309 mapas, 103 por variante. Se pudo recorrer todo el piso en ambas direcciones. Las criptas admitieron 97 atajos y descartaron 6. Las ruinas y cavernas admitieron 103 cada una. Ahorro local acumulado de 512, 594 y 714 pasos respectivamente. No mide el tiempo de partida ni la distancia ahorrada para completar el mapa.

Pendiente con A `godot --headless --path . --script res://tests/world_v2/dungeon_layout_act3/smoke.gd`. Contrastar 15 firmas en cuatro dificultades, cerrar las brechas y verificar que el recorrido anterior era mayor. Revisar al guardián y ambos extremos de los atajos en la vista.
