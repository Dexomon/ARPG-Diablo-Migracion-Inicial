# 147B · Ramales de las mazmorras del bosque

Entrega 094C apilada sobre #508. La cripta gana nichos en cruz, las ruinas una galería acodada y las cavernas una bifurcación de raíces. Se buscan paredes libres a partir de la semilla y del identificador de sala. Cada saliente toca una única celda del suelo previo. Se descarta si invade otro pasillo, el borde, una sala o un ramal ya colocado. Entrada y guardián quedan sin ramales propios. Se conserva el recorrido principal, las rutas de vuelta y el presupuesto original. No se agregan spawns, recompensas ni secretos.

## Comprobaciones independientes

Python 3, `python3 -B tests/world_v2/dungeon_layout_act1/oracle.py`. Se reconstruye fuera de Godot la geometría de 090B desde su catálogo y se leen las tres formas de 147B. Semillas de 0 a 99, 1337, 2026 y 4294967295. En 309/309 proyecciones hubo al menos un ramal conectado y la distancia mínima desde la entrada hasta cada celda original se conservó. Entre 1 y 3 ramales en cripta, 2 y 5 en ruinas, 1 y 7 en cavernas. Es una comparación independiente de geometría. No ejecuta GDScript ni simula combate.

Node 24.22.3, ejecutar desde la raíz Godot `for f in tests/world_v2/dungeon_*/oracle.mjs; do node "$f" || exit 1; done`. Pasaron los siguientes oráculos previos.

| Área | Casos | Comprobaciones |
|---|---:|---:|
| Distribución de entradas | 450 | 1561 |
| Geometría física anterior | 1800 | 16231 |
| Encuentros por sala | 1800 | 48200 |
| Rutas secretas | 450 | 4500 |
| Variantes | 1800 | 12630 |

Pendiente con A, tras importar la base B146 más el parche en una copia separada, ejecutar `godot --headless --path . --script res://tests/world_v2/dungeon_layout_act1/smoke.gd`. El ensayo comprueba 60 combinaciones candidatas, compatibilidad 090B y 091B, conectividad, preservación del presupuesto, corrupción y retorno a V1. No se ejecutó Godot por instrucción de Dexo. Ver contracts/GODOT-147B.md antes de consumir. No se modificó el modo Expedición.
