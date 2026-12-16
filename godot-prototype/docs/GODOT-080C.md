# GODOT-080C · Efectos de habilidades de Edran

Rama `feat/godot-080c-skill-signatures`, sobre #424, `b2dd9cc229080243008b78404ef3bb90b9cd713b`. Conserva el Refugio de 128A y la presentación de 079C. Revisión de A pendiente.

[Ver el video de 18 ejemplos](skill_ink/edran080.mp4) · [Ver las 140 habilidades por clase en PDF](skill_ink/atlas.pdf)

![Cólera Divina, Tormenta Eléctrica, Torbellino, Agujero Negro, Juicio y Mil Puños](skill_ink/motions.jpg)

[Seis motivos de área](skill_ink/skills.jpg) · [Cinco rayos e invocación](skill_ink/beams.jpg)

Estas muestras proyectan geometría de los efectos fuera de Godot. Ilustran un motivo o una fase por habilidad con escala, cámara, blancos y tiempos de ejemplo. El video dura 11 segundos. El PDF usa la numeración de lectura 1–20 para los índices internos 0–19. La carpeta de muestras tiene `.gdignore` y puede omitirse al distribuir el juego.

## Qué cambia en combate

Las siete clases tienen veinte combinaciones propias de movimiento, material y número de acentos. Cada una dibuja un sello distinto al lanzarse. Las cinco runas por habilidad comparten la base y añaden de una a cinco marcas. El elemento de la runa puede cambiar la paleta y sus operaciones disparan los efectos correspondientes del juego. Se mantienen los cálculos de daño, recargas, costes, objetivos y estados. Una habilidad que sólo infligía daño conserva esa regla.

| Clase | Qué observar |
| --- | --- |
| Guerrero | Golpe Sísmico abre grietas ramificadas. Torbellino arrastra hojas en una espiral y sigue la zona real. |
| Cazador | La trampa tiene dientes y tensores. Las salvas aterrizan en sus puntos de dispersión y el búmeran invierte su estela al volver. |
| Arcanista | Prisión Glacial levanta pilares. El meteoro anticipa la caída y Cadena de Rayos une los blancos seleccionados en orden. |
| Paladín | Los martillos giran. La protección rodea al personaje y distingue el impacto absorbido de la rotura. Las alas se abren de frente a la cámara. |
| Asesino | Los tajos se cruzan sobre la víctima. Veneno despliega un enjambre. Las marcas muestran el tiempo que falta para detonar. |
| Nigromante | La lanza de hueso, calaveras, invocaciones y enlaces de contagio tienen siluetas distintas. El flujo de drenaje regresa al lanzador. |
| Monje | Se distinguen el puño, la palma abierta, los pétalos de ki y las ráfagas de Mil Puños. |

Los indicadores de ralentización, aturdimiento y vulnerabilidad siguen los contadores del enemigo. Dientes a los pies, destellos orbitales y una marca doble permiten distinguirlos por forma. Los efectos de empuje y atracción recorren el desplazamiento efectivo tras la colisión. El fuego sube, las gotas de veneno caen y las cruces de curación requieren que la operación recupere vida.

## Conexión y límites

- `scripts/arena.gd` y `tools/world_v2/combat_preview.gd` ya instancian `scripts/integration/skill_runtime.gd`. Para ensamblar, tomar el runtime y los cinco scripts de `scripts/expeditions_c/skills/` juntos. No se requieren escenas, recursos importados, opciones de menú ni migración de partidas.
- `score.gd` lee el ID de `Specs.compose`, la clase canónica, la runa y la dirección. Los sellos usan pares XY, con un espacio para levantar el trazo. Al cambiar el orden del catálogo se debe revisar la correspondencia de los nombres.
- `stage.gd` conserva el diseño del lanzamiento en trabajos diferidos, canales, daño periódico y anclajes. Usa el reloj del runtime, referencias débiles y las posiciones reales de trayectorias e impactos. Un rayo adicional en la capa de mundo recorta la representación de los haces. La selección de víctimas sigue usando las consultas de combate existentes.
- `figures.gd` dibuja proyectiles, compañeros, torretas, contactos y haces. `motions.gd` define la evolución de los motivos. `strokes.gd` reúne los trazos en un MultiMesh transparente creado al primer uso, sin luces dinámicas ni temporizadores por partícula. La cola de una estela guarda hasta siete posiciones.
- Máximos por runtime de 2.048 trazos, 56 pulsos, 20 impactos pequeños y 24 enemigos con indicadores. Bajo mucha carga se priorizan trayectorias y protección. Algunos efectos pueden quedar incompletos. Los límites visuales no intervienen en la simulación. Los motivos son indicios visuales, no polígonos exactos de colisión.
- `clear_flights()` descarta los efectos al salir de la expedición o reiniciar. La pausa y el inventario detienen el reloj de los efectos. Se conserva la presentación general de impactos de la sesión.

## Verificación realizada sin Godot

En Linux con Python 3.12.14, sobre una copia de `play/godot` en `3f6f79e` con la fuente de este cambio superpuesta, pasaron los **17 scripts Python** de `tests/integration_qa_v2/`. Desde la raíz del proyecto ensamblado se pueden repetir así.

```bash
set -e
for script in tests/integration_qa_v2/*.py; do
    python3 -B "$script"
done
```

- `skill_signatures.py` cruza el catálogo, las declaraciones de los efectos y las referencias de los scripts. Encontró 7 clases, 41 tipos, 140 sellos distintos, 140 combinaciones diferentes, 50 movimientos, 20 figuras y 840 entradas contando base y runas. Son comprobaciones estáticas.
- `git diff --cached --check` y revisión de delimitadores, declaraciones y referencias directas. Comparación auxiliar con `b2dd9cc` de 140 sitios de llamada seleccionados de combate en orden de código, omitiendo el nuevo argumento gráfico de la explosión. Se conservaron los argumentos de juego y las escrituras revisadas de estados, recursos y recargas.
- Un cálculo auxiliar externo tradujo las expresiones geométricas de los motivos, figuras, contactos, haces y acompañantes a Python. En 21 instantes de 0 a 1 por habilidad se obtuvieron 2.940 muestras finitas. Los 140 motivos con color resultaron diferentes en el instante 0,45. Chromium proyectó trazos para el PDF y FFmpeg codificó el video. Esta comprobación puntual no ejecuta GDScript, física ni materiales del motor.

## Pendiente para A

El propietario reservó las pruebas de Godot para A. Quedan pendientes la compilación, las regresiones de simulación, la inspección visual en ambos modos y la medición de rendimiento. Desde una copia ensamblada con los recursos importados, ejecutar cada prueba y revisar también los mensajes de error del motor.

```bash
godot --headless --path . --script res://tests/integration_qa_v2/skill_signatures.gd
godot --headless --path . --script res://tests/skill_execution_core/test.gd
godot --headless --path . --script res://tests/skill_execution_core/gameplay.gd
godot --headless --path . --script res://tests/skill_execution_core/advanced_gameplay.gd
godot --headless --path . --script res://tests/skill_execution_core/effects_gameplay.gd
godot --headless --path . --script res://tests/ui/skill_gameplay_smoke.gd
```

1. En campaña y Expediciones, probar una habilidad inicial y una avanzada por clase. Comprobar suelo, altura, oclusión en paredes y legibilidad sobre enemigos, avisos hostiles y HUD. Girar el apuntado al abrir las alas.
2. Lanzar un meteoro y cambiar de habilidad antes del impacto. Superponer una marca, un escudo y un canal. Probar eco y runas elementales. Verificar que se mantengan origen, color, tiempos y coste por activación.
3. Comprobar que el drenaje viaje hacia el personaje. Con vida llena, comprobar que no aparezcan cruces de recuperación. Comparar empuje contra un muro y contra un jefe inmóvil. Consumir parcialmente y agotar un escudo.
4. Pausar, abrir inventario, volver al Refugio durante una lluvia, morir y cambiar de personaje. Comprobar ausencia de estelas, aliados y marcas residuales.
5. Acumular órbitas, invocaciones, áreas, contagio y salvas en una horda. Comparar tiempo de cuadro, memoria, coste del primer lanzamiento y saturación frente a #424 en el mismo equipo. Revisar transparencia con el renderizador de compatibilidad.
