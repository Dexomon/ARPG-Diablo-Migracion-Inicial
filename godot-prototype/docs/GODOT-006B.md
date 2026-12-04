# GODOT-006B — Mazmorras procedurales físicas y jugables

Base PR #45 1e872ff2cfa96ba124a419074abf1bac48095637. Núcleo B #44 fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a (12 blobs originales sin cambios) y Codex 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Rama feat/godot-006b-dungeon-gameplay, entrega acumulativa sin merge ni cambio web.

## Juego
M abre panel de actividades en calibrado: Cripta del Velo Cenizo (Nv 1, 5 salas), Ruinas de la Aguja Partida (Nv 10, 7 salas), Cavernas de la Raíz Umbría (Nv 20, 9 salas). F7/F8 ajustan dificultad próxima; cualquier nivel no elegible se muestra deshabilitado. Dos clics para cambiar. Seed uint32 y perfil de cada spawn fijo. Arena y mazmorra son zonas hijas sustituibles, no se reinicia SceneTree ni se recrea el personaje. Vida, recurso, pociones y efectos transitorios sí se reinician al entrar y salir (igual que expedición nueva). Minimap de terreno completo, jugador azul y salida roja/verde. E recoge antes de salir. Salida requiere todos los enemigos incluido jefe, contacto 1.45 unidades y ray libre.

Terreno por tiles a escala 3 unidades; muros de dos unidades y colisiones estáticas agrupadas por segmentos horizontales. Enemigos conservan windup y daño de Balance y persiguen con BFS inverso compartido cuando el ray está obstruido. Los modelos existentes se reutilizan como placeholders, no son los modelos finales de cada arquetipo. No hay navegación de multitudes, fog-of-war, cámaras adaptativas, variaciones de arte ni comportamiento elemental nuevo. Loot fuente "normal" para frágil/normal/resistente, "élite" y "jefe" exactos; nivel y dificultad de encuentro se congelan, playerLevel se captura al matar. DungeonRun y RewardIssuer evitan duplicados; no premia dos veces la salida. Como #42, ingreso, pieza y XP son autoridades separadas, no una transacción conjunta ante errores excepcionales; el estado muestra rechazo de ingreso.

F6 guarda personaje; al cargar se vuelve a una arena nueva, no a mitad del laberinto. F9/N requieren salir antes de usar; R en mazmorra viva muestra confirmación de abandono; derrotado R vuelve si guarda correctamente. M también permite abandonar con doble confirmación; botín no recogido se descarta. Si falla guardado no se cambia mundo, ni se consumen permisos de salida. En --no-save las transiciones preservan personaje en memoria; cerrar/reiniciar el proceso descarta todo. Demo y training mantienen la arena y sin M. No cambió schema de checkpoints. No hay aún fisuras/contratos, multijugador ni campaña física.

## Pruebas ejecutadas
Godot 4.7.2 Linux headless. Montaje con modelos del Guerrero y esqueletos y core real importado sin errores.
- 46/46 dungeon_gameplay_smoke: 3 actividades, restricciones, 2 clics M, posición de nodos y perfiles, muro sólido y movimiento WASD contra muro, cadena completa BFS, perseguidor físico alrededor de un obstáculo, ingreso/XP/loot/élite, duplicados, salidas bloqueada/remota, fallo de guardado, retorno, derrota y abandono, nueva instancia restaura mismo equipo y wallet, nivel/recibos exactos y XP con diferencia absoluta <1e-9 por roundtrip JSON.
- 5/5 dungeon_disposable_smoke: --no-save, ingreso real, salida con tecla E, conserva personaje y XP sin checkpoint.
- 6910/6910 en suite de B con Balance (1236 layouts). 6465/6465 sin core; 1/1 en standalone, --demo y --training, sin menú de mazmorra.
- Regresiones montaje real: clases 140, switch 8, combate 28, perfil 24, Paragon 15, guardia de equipo 9, resonancias 46, arena 34, inventario 30, habilidades 24, misiones 14, progresión 35, rareza 497, Loot 37, gema 14, taller 39: 994/994. Sin modelos también (arena 21/21). Node 163/163.
- Sin pruebas físicas en Windows/GPU, ni sesión larga de usuario; las geometrías y balance se verificaron en headless. Las pruebas de derrota directa ejercitan la señal real, no prueban ganar cada encuentro jugando manualmente.
- Instalador exporta árbol de Git y núcleo fijado, incluye B sin fusionar su rama y manifiesto de procedencia.
```sh
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot-Mazmorras"
godot --headless --path ../Edran-Godot-Mazmorras --editor --import --quit
godot --headless --path ../Edran-Godot-Mazmorras --fixed-fps 60 --script tests/dungeon_gameplay_smoke.gd -- --require-dungeon
godot --headless --path ../Edran-Godot-Mazmorras --fixed-fps 60 --script tests/dungeon_disposable_smoke.gd -- --no-save
godot --headless --path ../Edran-Godot-Mazmorras --script tests/dungeons/dungeon_smoke.gd -- --require-balance
```
Siguiente A: 005C inventario canónico de habilidades SK/COST/UNLK y control de desbloqueos; integrar 006C después de que B entregue. No modificar rutas B. Consultar docs/team en coordination/edran.
