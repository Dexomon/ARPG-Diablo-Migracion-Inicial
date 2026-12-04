# GODOT-006A — Núcleo procedural de mazmorras y actividades

**Responsable:** Programador B (ChatGPT), 2026-12-04, Argentina.
**Base:** PR #42 `feat/godot-004b-combat-character-session`,
`58c498efac0bbc6415beb33951df0c30c028db3b` (checkout inicialmente limpio).
**Rama:** `feat/godot-006a-dungeon-layout`.
Entrega para revisión, no merge. [Contrato público](../contracts/DUNGEON_API.md).

## Implementación y alcance

- `scripts/dungeons/dungeon_catalog.gd`: tres actividades originales
  (crypt, ruins, caverns), copias defensivas y arquetipos de Balance.
- `scripts/dungeons/dungeon_generator.gd`: rejilla de salas no solapadas,
  corredores ortogonales, PRNG local reproducible, entrada/salida,
  spawns únicos y exactamente un jefe. No crea Node ni escena.
- `scripts/dungeons/dungeon_validator.gd`: comprueba forma y tipos,
  límites antes de recorrer, geometría, catálogo y BFS de todo piso;
  compara con regeneración canónica sólo después de acotar la entrada.
- `scripts/dungeons/dungeon_run.gd`: autoridad local de objetivos en una
  sola instancia, derrota idempotente y finalización única, sin recompensas.
- `tests/dungeons/dungeon_smoke.gd`: suite independiente headless y
  variante opcional de compatibilidad Balance; .gd.uid generados por Godot.
- `contracts/DUNGEON_API.md`: contrato v1, orden de carga, ejemplo para
  futura escena y límites de autoridad.

Sólo se crean archivos en las cuatro rutas asignadas, incluyendo UID
adjuntos. No se modifica arena, jugadores, enemigos, inventario,
progresión/guardado, HUD, taller, instalador, balance, loot, JS ni contratos
existentes. AGENTS/HANDOFF/TASKS/TESTING leídos; el informe y contrato
nuevos sustituyen la actualización de documentos compartidos para esta
entrega paralela. Programador A puede consumir las cuatro clases sin
esperar otro montaje ni importar internals.

## Decisiones provisionales y límites

1. Niveles mínimos cripta/ruinas/cavernas 1/10/20, 5/7/9 salas, dimensiones
   de sala 5–8/6–9/7–10 y mapa 38×26/41×41/44×44. Nombres, acceso,
   densidad, tamaños y distribución son datos de prototipo, pendientes de
   canon y ajuste por medición jugable.
2. Algoritmo simple y acotado: salas dentro de una cuadrícula de tres
   columnas, posiciones/tamaños y giro de cada corredor derivados de LCG
   uint32 local. Ruta serpenteante conectada por L de ancho una celda.
   No hay bifurcaciones, puertas cerradas, secretos, obstáculos, decoración
   ni colocaciones de escena; el motor todavía no usa esta geometría.
   La bifurcación futura, anchura de corredores y colisiones requieren
   pruebas de navegación física. No es diseño final de actividades.
3. Una sala de entrada sin enemigos, salas intermedias con 2+dificultad
   enemigos y sala final con un jefe de nivel +1 (máximo 70). No hay
   spawns fuera de salas, ni enemigos sobre entrada/salida ni posiciones
   duplicadas. Dificultad 0..3 aumenta densidad; daño, XP, loot,
   vida y dificultad matemática corresponden exclusivamente a Balance
   y las autoridades de combate/recompensa. No tormentos, fisuras,
   contratos de misiones ni objetivos secundarios.
4. MinLevel se exige en generate/validate. Las solicitudes fuera del rango
   fallan; no se ajustan silenciosamente. Versión fija edran-dungeon-1,
   validación estricta con regeneración; cambiar el catálogo/algoritmo
   semántico requiere versión nueva. No acepta mapas editados ni JSON
   crudo (tipos numéricos flotantes); no es anti-cheat.
5. Salida tras derrotar todos los spawns; jefe primero no basta. Una
   instancia por expedición; complete() consume el permiso, no repite
   evento. RunId provisto por escena, no generado por este módulo.
   La baja lógica no acredita premio; recibos/identidades y autorización
   de contacto con salida son responsabilidad del sistema ya existente.
6. Sólo memoria. No guardar expedición ni estado de escena; tampoco
   persistir, modificar o reconstruir el personaje. Próximo lote:
   montaje y adaptador de escena que transforme celdas en suelo, paredes,
   actores y portal, conecte perfiles/recibos de la autoridad existente,
   y ensaye dirección, escala/colisiones, recorrido de salida y derrotas
   naturales. La integración no forma parte de 006A.

## Evidencia ejecutada

Linux, Godot Engine **4.7.2.stable.official.ed1daf0bf**. Pruebas reales
headless, ninguna interfaz gráfica ni prueba de Windows. No se instalaron
dependencias.

Desde raíz del repo:
```sh
godot --headless --path godot-prototype --script tests/dungeons/dungeon_smoke.gd
```

- **6465/6465 comprobaciones**, 0 fallos, exit 0; 3,64 s de tiempo de
  proceso en esta sesión. 1236 layouts válidos: 103 semillas por cada
  actividad × las 4 dificultades; 103 valores distintos (0–99,
  2147483648, 4294967294, 4294967295). Niveles variables con 70 incluido.
  Por layout: metadatos, validador, igualdad en regeneración, BFS y
  geometría independiente. Más de 90 geometrías distintas en cada grupo
  de 103 semillas.
- Pruebas adicionales: RNG global inalterado, arrays de catálogo tipados
  y desconectados, huella estable, copias, límites de semilla/nivel/
  dificultad/minLevel, ausencia/corrupción de campos, tipos y tamaños
  inflados, ciclos, solapamientos, arquetipos/jefes/IDs/coordenadas
  adulterados, entrada/salida aislada, piso inaccesible, ID de sesión
  vacío/excesivo, configuración atómica, derrota repetida, salida
  bloqueada, finalización repetida y sesiones independientes.
- Huella SHA-256 de JSON ordenado para crypt/713/7/2, fijada en prueba:
  `d9ce0680f1acf5373b57801f87b964637ef897939147013b0df7fb981464c2e4`.

### Compatibilidad con núcleo real sin incorporarlo al PR

Se extrajo por git archive sólo `godot-prototype/balance/` del commit
#39 `7818be89b3db411dcccfb47e3ef5a78963009bed` a un directorio temporal
separado. Allí se copiaron project.godot y las dos carpetas de 006A:

```sh
godot --headless --path <temporal>/godot-prototype --script tests/dungeons/dungeon_smoke.gd -- --require-balance
```

**6910/6910**, 0 fallos, exit 0; 3,61 s. Incluye las 6465 comprobaciones
anteriores, carga real de balance/encounter.gd y 444 perfiles de spawn
adicionales de 24 layouts (3 actividades × 4 dificultades × niveles
mínimo y 70) aceptados por enemy(), con archetype, level y difficultyIndex
coherentes. No se crea copia del core dentro de la rama.

### Regresión del gameplay base

En una copia temporal completa de #42 con los scripts nuevos (sin assets
ni núcleo opcional, datos de usuario aislados por XDG_DATA_HOME), importación
`godot --headless --path <temporal>/godot-prototype --editor --import --quit`
exit 0, sin avisos/errores. Se conservaron sólo los UID de archivos nuevos.
Después, cada suite con
`godot --headless --path <temporal>/godot-prototype --fixed-fps 60 --script tests/<suite>.gd -- --demo --no-save`:

| Suite existente | Resultado | Código |
|---|---:|---:|
| smoke | 21/21 | 0 |
| inventory_smoke | 30/30 | 0 |
| abilities_smoke | 24/24 | 0 |
| quest_smoke | 14/14 | 0 |
| progression_smoke | 31/31 | 0 |
| loot_odds_smoke | 497/497 | 0 |
| Total de regresión | 617/617 | 0 |

No se ejecutó ensamblador acumulativo, gameplay calibrado completo con
modelos, UI gráfica, movimiento físico en mazmorras, ni pruebas Windows.
No se reivindica que 006A sea una actividad jugable: éste es el núcleo
de generación/validación/objetivo en memoria. El siguiente programador
debe respetar `DUNGEON_API.md` y administrar las rutas compartidas.
