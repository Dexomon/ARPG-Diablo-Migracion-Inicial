# GODOT-078C · El Refugio amurallado

Entrega de C para revisión de A en campaña. Parte de GODOT-127A, `50f7735`, la base de juego de la distribución `7618944`. El cambio se limita al Refugio de campaña y sus cuatro interiores. Los cinco centros regionales V2 conservan sus planos.

![Vista aérea del Refugio con las calles y el recinto](refuge_c/villa.jpg)

## Cómo recorrerlo

El recinto pasa de 50 × 50 a **76 × 76 metros**. Desde el punto de llegada se puede tomar la calle de los talleres hacia la herrería y la tienda, o cruzar la plaza hacia el gremio y el templo. La piedra de tránsito y el camino al mundo mantienen su posición. El minimapa dibuja las calles, las fachadas, los objetivos y los accesos con la misma escala.

- **Cuatro edificios visitables y doce viviendas privadas**. Las viviendas dan forma a los barrios y no tienen interacción. Hay 19 vecinos en 11 circuitos, además de los personajes de servicio. Los puestos, huertos, jardineras, faroles y chimeneas distinguen las calles.
- **Cuatro portones**. Al oeste se accede a la Cripta, al norte a las Ruinas y al este a las Cavernas con sus requisitos habituales. El portón sur queda cerrado, sin destino jugable.
- **Un umbral por edificio visitable**. Antes, la posición del círculo se definía aparte de la casa. Ahora el centro queda sobre el eje de la puerta, a 1,45 m de la fachada para que el anillo de radio 1,19 m se vea completo. El punto de interacción y la vuelta del interior usan esa posición. Se rechaza la entrada lateral a más de 1,36 m del eje.
- **Visibilidad**. Los edificios y tramos de muralla interpuestos entre la cámara y el personaje pasan a ser translúcidos. Se conserva la colisión cuando la fachada se atenúa.

| Fachada de la herrería | Portón norte |
| --- | --- |
| ![Chimeneas y entrada de la herrería](refuge_c/forja.jpg) | ![Portón de la muralla](refuge_c/porton.jpg) |

## Interiores

Cada planta tiene una entrada despejada, un recorrido de vuelta y lugares fijos para sus oficios. El punto de llegada queda a 2 m de la salida para evitar que se active de inmediato.

| Herrería · losas, horno, yunque y armeros | Tienda · tablones, mostrador, vitrinas y joyería |
| --- | --- |
| ![Herrería](refuge_c/herreria.jpg) | ![Tienda](refuge_c/tienda.jpg) |
| **Gremio · tablón, mesas y cocina** | **Templo · nave, altar y mesa de mapas** |
| ![Gremio](refuge_c/gremio.jpg) | ![Templo](refuge_c/templo.jpg) |

Las siete vistas se renderizaron en Blender 4.3.2 a partir de los GLB estáticos. La iluminación es de estudio. Godot agrega los personajes, la señalización, los círculos, los efectos y parte de los árboles.

## Mantenimiento

- Editar las parcelas y calles en `tools/refuge_c/district.py`, las fachadas en `buildings.py` y las plantas en `rooms.py`. Regenerar los cinco GLB y `scripts/towns_c/quarter_plan.gd` juntos para que compartan coordenadas. Los recursos ya están incluidos.
- `scripts/towns_c/district_art.gd` monta los modelos, colisiones y efectos. `refuge_view.gd`, `refuge_map.gd` e `interior_pilot.gd` consumen el plano. El generador de interiores sigue admitiendo la ruta por semilla cuando se omite el plano fijo. Se conservan los identificadores, el catálogo de servicios y el validador.
- No se cambian los guardados, las reglas de economía, el combate ni el ensamblador. A debe incluir los GLB nuevos y los scripts del plano en la distribución antes de importar.

Desde `godot-prototype/`, para regenerar recursos y vistas de revisión por separado

```sh
python3 -B tools/refuge_c/build.py
blender -b -t 6 --python-exit-code 1 -P tools/refuge_c/gallery.py
```

## Comprobaciones realizadas

**15 de 15** scripts Python de `tests/integration_qa_v2/` terminaron correctamente en una copia temporal con los recursos de la distribución `7618944` y los archivos de esta rama superpuestos. Para repetir desde la raíz del proyecto ensamblado

```sh
set -e
for script in tests/integration_qa_v2/*.py; do
    python3 -B "$script"
done
```

- `refuge_wards.py` regeneró en memoria los cinco GLB y el plano con coincidencia byte a byte. Comprobó índices, geometría, color, normales y la posición de los cuatro accesos respecto a los modelos. La búsqueda sobre el pavimento con paso de 0,5 m alcanzó los 16 umbrales, 11 marcadores activos, cuatro portones y la plaza.
- La misma prueba encontró paso alrededor de los muebles hasta los nueve personajes de servicio y la salida de cada interior. Las plantas tienen 57, 57, 67 y 49 celdas de piso respectivamente.
- `town_paths.py` detectó interferencias durante el trazado inicial. Tras ajustar los recorridos, las 2.139 muestras de las 11 rutas del Refugio quedaron despejadas con margen para el grupo y el desplazamiento lateral. También pasaron las 5.390 muestras de los centros V2.
- Se generaron las siete vistas y se revisó el diff con `git diff --cached --check`. La comprobación geométrica usa el plano exportado y colisiones simplificadas.

## Pendiente con A en Godot

Por indicación del propietario, **no se ejecutó Godot**. Quedan por comprobar la importación, la compilación de GDScript, la física real y el rendimiento. Tras ensamblar e importar el proyecto, ejecutar desde su raíz

```sh
set -e
for test in integration_qa_v2/refuge_wards interior_core/interior_smoke refuge_equipment_smoke world_detail/detail_smoke campaign_gameplay/test waypoint_core/waypoint_smoke; do
    godot --headless --path . --script "res://tests/$test.gd"
done
```

1. Entrar en campaña con un personaje descartable y repetir con una copia de una partida previa. Revisar llegada, piedra de tránsito, puerta al mundo, alijo, taller y Cubo.
2. Acercarse lateralmente a cada fachada. Confirmar que sólo en el umbral aparece la interacción. Pulsar E, hablar con cada personaje y volver por la salida. Confirmar que se reaparece ante la misma puerta.
3. Seguir el minimapa hasta los tres portones de actividad y revisar bloqueos por nivel y retorno. Verificar que el sur permanece cerrado.
4. Caminar tras tejados, pilares y torres. Revisar la ocultación, la legibilidad de los rótulos, el encuentro con grupos de vecinos y el tiempo de cuadro en los equipos objetivo.
