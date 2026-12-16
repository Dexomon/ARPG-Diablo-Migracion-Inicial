# GODOT-081C · Ataques de enemigos y grupos irregulares

Rama `feat/godot-081c-enemy-attacks-packs` sobre #425, base `b98d05d0781ca6b52894b4a9cbe10e541f6e1b64`. Requiere los trazos y figuras de 080C. Conserva la pila de 128A, 079C y 080C. Pendiente de validación de A.

[Video de 12 ataques](enemies_c/ataques.mp4) · [Preparación](enemies_c/preparacion.jpg) · [Impacto](enemies_c/impacto.jpg) · [Guardianes](enemies_c/guardianes.jpg)

![Ejemplos de distribución irregular en terreno abierto](enemies_c/grupos.jpg)

La lámina simula grupos de 10, 15, 22 y 30 integrantes. El círculo punteado muestra la referencia de 10 m y sólo aparece en esta guía. El video de 11,5 segundos usa proyecciones externas de modelos del repositorio, curvas de pose y trazos con escala de presentación y tiempos normalizados. No se ejecutó Godot. `docs/enemies_c/` lleva `.gdignore` y se puede omitir en la distribución.

## Cómo se leen los ataques

Se conservan los cuatro avisos de suelo y el instante de resolución. Las luces marcan la preparación dentro del área comprometida. El ataque mantiene la dirección o el centro que fijó al empezar, aunque el jugador se mueva. Cuando se resuelve se dibuja el remate, con destellos sobre el objetivo sólo si aceptó el golpe. Es posible esquivar y ver que el ataque cae en el lugar vacío.

- Los lobos se agazapan antes de saltar. El lobo de hielo deja colmillos de escarcha. El escorpión arquea la cola, la araña proyecta gotas y el murciélago cae con ambas alas.
- Los arqueros tensan y sueltan. La línea del espectro se retuerce y la del diablillo deja ascuas. El caballero barre, el gólem levanta escombros y el Ent abre raíces.
- El mago pliega un prisma y el diablillo de lava hace brotar pequeñas erupciones. El cultista conserva su ataque cercano de reserva.
- El Rey Esqueleto despliega una corona, la Matriarca teje su abanico, el Coloso abre respiraderos, el Señor del Vacío absorbe filamentos y el Dragón barre el frente con fuego. El pulso de fase tiene su propia preparación.

`scripts/expeditions_c/enemy_motion.gd` define 22 familias y cinco jefes. Genera clips derivados de las pistas de transformación originales. Muestrea la extensión en el momento de contacto, agrega gestos por articulación y termina durante la recuperación. La caché admite 96 combinaciones de animación original y gesto. Los modelos y sus recursos de animación compartidos se mantienen intactos.

`scripts/enemy.gd` inclina y desplaza únicamente la presentación del actor. Delega el dibujo a `scripts/expeditions_c/enemy_fx.gd`. Cada contenedor usa un lote compartido, con referencias débiles, un máximo de 2.048 trazos y desactivación en reposo. Si se satura, pueden omitirse acentos. El aviso de peligro original sigue dibujándose por separado. `Attacks.contains`, visión, daño, alcance y recuperación conservan la autoridad. Las estelas de los ataques a distancia no crean una segunda colisión.

## Distribución

`scripts/expeditions_c/pack_scatter.gd` genera posiciones XZ con una secuencia local derivada de semilla e identificador. Combina dos concentraciones descentradas con puntos libres, separación decreciente hasta un mínimo de 1,02 m y radio máximo de 10 m para la distribución nueva. Comprueba el suelo en las cuatro esquinas de un margen de 0,68 m. Si escasea el espacio ensaya sitios más juntos en la celda central. Los actores pueden abandonar el círculo al patrullar o perseguir.

- En campaña, `scripts/integration/region_population.gd` conserva el sorteo de centros, cantidades, arquetipos e IDs. Después de elegir todos los centros, cada grupo puede aprovechar celdas cardinales libres de uso exclusivo. Las emboscadas de eventos quedan en su celda y los acompañantes dejan de formar una diagonal fija. El guardián y las apariciones individuales conservan sus anclas.
- En Expediciones, `scripts/integration/world_v2_population.gd` y `scripts/expeditions_c/formation.gd` usan sólo las celdas contiguas del grupo. Consideran al jugador, los actores vivos y los supervivientes guardados antes de activar. Si no cabe el grupo completo queda pendiente y su índice se conserva. El índice de aproximación sigue usando los anclajes originales. Las ocho tácticas siguen definiendo turnos y flancos.
- En una restauración mixta los supervivientes conservan su posición exacta y los miembros nuevos se dispersan en sus celdas originales. En este caso se prioriza el guardado sobre el radio conjunto. Los guardianes de V2 siguen fuera del reparto. Las posiciones pueden cambiar la distancia de contacto y la proximidad a un líder aunque las reglas de combate y recompensas sean las mismas.

## Comprobaciones realizadas

Linux, Python 3.12.14. Copia de `play/godot` en `3f6f79e` con la fuente superpuesta. Pasaron los **19 controles Python** de `tests/integration_qa_v2/`, la comprobación de espacios y la revisión estática de referencias directas, declaraciones y delimitadores.

- `enemy_attacks.py` cruzó las 79 entradas del registro con el catálogo, los 27 perfiles y 50 recursos de animación con 304 canales de transformación.
- `pack_scatter.py` modeló 2.870 grupos. En 15 se usó la distribución compacta. Separación mínima de 1,0200 m, radio máximo de 9,9997 m y media de 9,31 m para el miembro más lejano en el conjunto de terreno abierto. Se verificaron bloqueos y repetición por semilla. Una primera reserva de emergencia no acomodó 15 actores en 6 m. Se corrigió la semilla de esa reserva y se verificaron por separado 15 en 6 m y 30 en 9 m con separación superior a 1,10 m.
- El control auxiliar de geometría evaluó 1.176 muestras de preparación y remate para los 27 perfiles y el pulso. También se proyectaron 297 poses a partir de transformaciones glTF de 27 modelos. Se compararon con #425 los sitios seleccionados de resolución de ataques y daño, sorteo de población y restauración. Estos controles externos no ejecutan el motor ni prueban colisiones reales.

Para repetir las comprobaciones de catálogo y distribución desde el proyecto ensamblado, usar Python sin dependencias externas.

```bash
python3 -B tests/integration_qa_v2/enemy_attacks.py
python3 -B tests/integration_qa_v2/pack_scatter.py
```

## Para A antes de integrar

Faltan importación, compilación, simulación y validación visual en Godot, por indicación de Dexo. Tomar juntos los siete scripts de juego, sin sustituir la base de 080C. Con la copia de prueba ensamblada e importada, revisar también los errores de consola.

```bash
godot --headless --path . --script res://tests/integration_qa_v2/enemy_attacks.gd
godot --headless --path . --script res://tests/integration_qa_v2/pack_scatter.gd
godot --headless --path . --script res://tests/integration_qa_v2/encounter_rhythm.gd
godot --headless --path . --script res://tests/encounter_gameplay_smoke.gd
godot --headless --path . --script res://tests/region_pack_activation_smoke.gd
godot --headless --path . --script res://tests/region_population_density_smoke.gd
godot --headless --path . --script res://tests/world_v2_population_smoke.gd
godot --headless --path . --script res://tests/region_dormancy_smoke.gd
```

1. Repetir una semilla en exterior y cueva. Comparar posiciones al primer contacto, miembros e IDs. Revisar pasillos, portales, cofres, paredes y grupos contiguos. Confirmar que ningún grupo se queda pendiente al liberar el suelo.
2. Guardar tras mover y herir enemigos, recargar y comparar posiciones, vida, bajas y escudos. Comprobar líder y refuerzos.
3. Probar círculo, abanico, disco y línea. Apartarse, interponer un muro y derrotar al atacante mientras prepara. Revisar que desaparezca el aviso y se conserve un único impacto válido. Inspeccionar el pulso de jefe, la vuelta al reposo y los modelos alternativos.
4. Comparar tiempos de cuadro y memoria con #425 durante la primera activación, un grupo grande junto a efectos de héroe, muerte, pausa y cambio de zona.
