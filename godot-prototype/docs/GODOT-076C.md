# GODOT-076C · Vecinos y oficios de Edran

Rama `feat/godot-076c-living-towns` sobre #416 (`27f6b1f`). Para la integración acumulativa de A después de #415 y #416. Sin promoción.

[Oficios e instructor](towns_c/oficios.jpg) · [Personajes de historia](towns_c/historia.jpg) · [Ejemplos de vecinos](towns_c/vecinos.jpg)

Las láminas se renderizaron en Blender 4.3.2 a partir del GLB. Muestran la geometría y el vestuario en pose de estudio. La luz, el encuadre y las muestras de vecinos son ilustrativos.

## Identidad y presencia

- `scripts/towns_c/roster.gd` especifica una combinación fija para los 21 retratos del catálogo y el instructor del campo de entrenamiento. Se conserva el tono de piel de los 21 retratos. Los nueve puestos de interiores, el instructor y los servicios autorizados de Expediciones se visten por identificador. El mismo personaje conserva su apariencia entre visitas. Cubo y alijo mantienen sus propias instalaciones.
- Los doce personajes de historia tienen modelo definido, incluido el personaje desaparecido. La campaña decide su presencia. Esta entrega no crea apariciones de personajes fallecidos, desaparecidos o todavía sin ubicación. Los observadores regionales sin identidad del catálogo siguen como propuestas.
- Cada visita genera vecinos anónimos con un generador aleatorio propio. `populate(routes, visit_seed)` acepta una semilla de prueba. Se combinan rostros, pelo o tocado, complexión, torso, prendas superiores e inferiores, mangas, piernas, calzado, bultos, accesorios, estatura y tintes. Cada visitante conserva su apariencia durante la visita. El aspecto de los vecinos no se guarda.
- `assets/edran_towns_c/wardrobe.glb` reúne 61 piezas rígidas. `citizen.gd` instancia dieciséis por personaje, reutiliza las mallas y aplica una textura de dieciséis muestras mediante las coordenadas UV. Las poses de trabajo, saludo, mirada, marcha y conversación se actualizan cerca de la cámara. Las figuras ambientales carecen de colisión, grupo de interacción y autoridad económica.

## Rutinas

`streets.gd` declara itinerarios en metros respecto del centro de cada patio. Verifica el recorrido y los márgenes contra el suelo, los puestos, accesos, piedra, llegada y salidas reales antes de crear cada grupo. Descarta un circuito si la proyección lo bloquea. La distribución actual admite once recorridos para 21 vecinos por pueblo en los cinco actos. El Refugio de campaña tiene otros cinco recorridos para nueve vecinos.

`town_life.gd` varía el ritmo y sentido de los circuitos. Los vecinos avanzan solos, en parejas y en tríos. Durante las pausas se miran, alternan el turno de hablar, gesticulan y asienten. Los puntos sobre la cabeza indican quién habla. No se escriben diálogos narrativos ni se emiten eventos de misión. Los vecinos se apartan visualmente del jugador. Los tiempos de encuentro y los circuitos son ambientales. No se agregó navegación de combate.

## Verificaciones

Desde la raíz de un montaje temporal con los recursos de `play/godot` 715fb86 y la fuente acumulada de A y C se ejecutaron los siguientes controles.

```sh
set -e
for suite in town_models town_paths hero_motion obsidian_menus hub_paths hub_links hub_art encounter_data contract_routes instance_routes arsenal_rigs arsenal_creatures
do
    python3 "tests/integration_qa_v2/$suite.py"
done
```

- Doce controles de datos, referencias y geometría terminaron sin error. Se verificó la regeneración binaria del GLB, 11.376 triángulos en el kit, normales, UV, suelas, 22 combinaciones fijas distintas y 2.156–3.068 triángulos por modelo fijo.
- El control independiente encontró un paso cerca de un puesto y una curva próxima a un árbol. Se desplazaron los puntos y se repitió el control. Pasaron 5.390 muestras de los once circuitos del trazado compartido de los cinco pueblos, con todos los puestos reservados, y los cinco circuitos del Refugio. También pasaron los 540 casos geométricos anteriores. El recorrido de referencias de Expediciones revisó 236 archivos y 240 dependencias.
- Para reconstruir el kit y las láminas, usar `python3 -B tools/towns_c/wardrobe.py` y `blender -b -t 6 -P tools/towns_c/gallery.py`. Los recursos ya están incluidos.

## Relevo de QA

No se ejecutó Godot por instrucción del propietario. En el montaje importado A debe ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/living_towns.gd` y la prueba de movimiento de #416. También queda revisar el servicio de comercio, los interiores, las misiones y la restauración de Expediciones.

1. En cada acto entrar al refugio, observar al menos 30 segundos y seguir una pareja desde el acceso hasta su siguiente parada. Revisar la visibilidad desde la cámara real, el giro y el cambio de interlocutor.
2. Visitar cada puesto, interactuar con E, cerrar y volver a entrar. Comparar apariencia, retrato y contacto tras viajar y restaurar una partida descartable. Comprobar los nueve servicios de campaña y al instructor.
3. Revisar solapamientos en giros, proximidad a letreros, contraste sobre nieve y ceniza, importación de las UV, tiempos de carga, memoria y FPS con varios grupos. No hay mediciones de rendimiento en motor.
