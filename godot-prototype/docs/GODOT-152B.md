# 152B por C · Registro técnico de las 15 variantes de mazmorra

Base de trabajo #531, a8e7a270, después de #525 y #528–531. El manifiesto separa la previsualización de los cinco actos del contrato V1. No se incluyen cambios en la arena, interfaz, archivos de partidas ni reglas de acceso.

## Reproducción desde godot-prototype

```sh
set -e
for t in tests/world_v2/dungeon_*/oracle.mjs; do node "$t"; done
for t in tests/world_v2/dungeon_layout_act*/oracle.py; do python3 -B "$t"; done
python3 -B tests/world_v2/dungeon_runtime_manifest/oracle.py
python3 -B tests/world_v2/dungeon_runtime_manifest/sweep.py
```

Se ejecutaron los cinco oráculos Node originales. En Python, 309 geometrías por acto, 1.545 en total, y otras 3.840 proyecciones de salas y galerías con 256 semillas nuevas por variante. Las 3.840 tuvieron espacio para una galería, mantuvieron la frontera, las posiciones de aparición y el retorno por suelo contiguo. La serie adicional evalúa la geometría previa al atajo glacial, verificado aparte en 149B. No demuestra disponibilidad para todas las semillas. En el primer intento la prueba adicional importó el archivo oracle.py de otro directorio. Se corrigió el orden de búsqueda y se volvió a ejecutar.

El control estático de Python contrastó las 15 identidades y rechazó 93 catálogos alterados en su propio modelo. Inspeccionó 18 scripts y 37 referencias preload directas. Las pruebas no ejecutan código GDScript ni miden navegación física o renderizado.

## Montaje a cargo de A

En la rama de B se mantienen los directorios originales. La copia ensamblada de A usada para el control corresponde a 5c3905bc con las propuestas #520–524 y #526–527 de C en una carpeta temporal. Ejecutar `python3 -B tests/world_v2/dungeon_runtime_manifest/oracle.py --assembled /ruta/al/godot-prototype-de-A` desde B antes de montar. La comprobación en memoria no escribe archivos. Exige coincidencia de los siete consumidores y dependencias que compara, referencias válidas, ausencia de colisiones y presencia de Balance.

Al copiar los cinco directorios dungeon_layout_actN y dungeon_runtime_manifest en scripts/world_v2 y tests/world_v2, mantener su estructura. Solo en la copia de A, proyectar los preload anteriores de esta forma, conservando el prefijo res://scripts/world_v2/.

| Origen de B | Equivalente en la copia de A |
|---|---|
| dungeon_layout_variants/layout_variants.gd | dungeon_layout_variants.gd |
| dungeon_layout_variants/layout_data.gd | dungeon_layout_variants_layout_data.gd |
| dungeon_room_encounters/room_encounters.gd | dungeon_room_encounters.gd |

Los módulos de A ya contienen esos tres destinos. Las diferencias encontradas solo afectan a rutas. No duplicar los módulos. Si sus contenidos cambian, revisar la diferencia antes de adaptar la importación.

## Pendiente en Godot con A

```sh
godot --headless --path . --script res://tests/world_v2/dungeon_runtime_manifest/smoke.gd -- --require-balance
for t in tests/world_v2/dungeon_layout_act*/smoke.gd; do godot --headless --path . --script "res://$t" || exit 1; done
```

Exigir cero errores y 15 preparaciones con el Bridge real. La rama B sola carece del directorio balance, por lo que el smoke informa la omisión y, con la opción indicada, debe fallar. Verificar rechazo del cambio de etiqueta de versión, alteración de tipos, semilla, perfiles ausentes y mezcla entre consumidor y planta. Revisar después los recorridos físicos en una copia de pruebas. La autorización para montar las nuevas variantes en el juego sigue pendiente.

## Repetir la proyección sin editar los dos proyectos

Desde B, apuntar ASSEMBLY a una copia de Godot de A. La opción de exportación genera solo los 18 GDScript de la serie para una revisión del diff. No copia el juego, no escribe en A ni en B, no instala y no activa los candidatos.

```sh
STAGE=$(mktemp -d)
python3 -B tests/world_v2/dungeon_runtime_manifest/oracle.py --assembled "$ASSEMBLY" --export "$STAGE/propuesta"
```

Se rechaza un destino existente, una referencia sin resolver o un archivo de destino de A en conflicto. Para probar la combinación, se proyectaron estos scripts en una copia temporal de 5c3905bc con #520–524 y #526–527. Los 30 controles Python de tests/integration_qa_v2 pasaron en esa copia. No validan que GDScript compile.
