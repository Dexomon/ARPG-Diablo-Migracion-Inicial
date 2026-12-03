# ARPG-008C2 — Primera colección de enemigos, jefes y NPC 3D

## Objetivo y límites

Entrega independiente sobre `main@5b748e8` (rama `feat/arpg-008c2-enemy-models`), reutilizando el taller `js/models-v2/` de [ARPG-008C1](ARPG-008C1.md) y consultando sin merge la biblia candidata de `origin/docs/arpg-world-001` (`04-gigantes-tharun.md`, `06-bosses-y-revelaciones.md`).

- **Sin cambios en motor o gameplay:** `js/main.js`, `index.html`, `legacy/`, `docs/world/`, Balance 2.0, Loot 2.0, guardados y pasivas permanecen intactos.
- **Previsualización aislada:** los 15 modelos nuevos se inspeccionan en `model-lab/` y se exportan a `assets/models-v2/creatures.gltf`. No están activados en el juego.

## Inventario de modelos (15 activos)

### 1. Jefes (5)

Conservan los identificadores efectivos `BOSSES` e índices `0..4` de `js/main.js`.

| ID | `gameId` (`BOSSES`) | Lore | Bioma | Rig | Escala | Triángulos | Mallas | Materiales | Altura visor |
|---|---|---|---:|---|---:|---:|---:|---:|---:|
| `rey-esqueleto` | `Rey Esqueleto` | BO-001 | Bosque Maldito | `heavy` | 1,38 | 2.584 | 49 | 10 | 2,89 m |
| `matriarca-arana` | `Matriarca Araña` | BO-002 | Desierto de Ceniza | `arachnid` | 1,45 | 1.720 | 30 | 5 | 1,48 m |
| `coloso-magma` | `Coloso de Magma` | BO-003 | Cumbres Heladas | `heavy` | 1,62 | 1.500 | 28 | 5 | 3,08 m |
| `senor-vacio` | `Señor del Vacío` | BO-004 | Ciudadela Caída | `floating` | 1,42 | 1.372 | 29 | 5 | 2,96 m |
| `dragon-ancestral` | `Dragón Ancestral` | BO-005 | Abismo Infernal | `dragon` | 1,50 | 1.908 | 34 | 5 | 2,54 m |

### 2. Enemigos comunes (4 familias × 2 variantes = 8)

Familias existentes en `EN3` de `js/main.js` (`skeleton`, `goblin`, `spider`, `golem`) con variantes coherentes por hábitat (`BIO`):

| ID | Familia (`EN3`) | Variante / Bioma | Rig | Escala | Triángulos | Mallas | Materiales | Altura visor |
|---|---|---|---|---:|---:|---:|---:|---:|
| `skeleton-crypt` | `skeleton` | Cripta (`Bosque Maldito`) | `biped` | 0,92 | 1.948 | 33 | 6 | 1,54 m |
| `skeleton-citadel` | `skeleton` | Ciudadela (`Ciudadela Caída`) | `biped` | 0,96 | 1.992 | 34 | 7 | 2,08 m |
| `goblin-forest` | `goblin` | Bosque (`Bosque Maldito`) | `biped` | 0,76 | 1.788 | 32 | 6 | 1,29 m |
| `goblin-ash` | `goblin` | Ceniza (`Desierto de Ceniza`) | `biped` | 0,78 | 1.872 | 32 | 7 | 1,26 m |
| `spider-cave` | `spider` | Caverna (`Bosque Maldito`) | `arachnid` | 0,75 | 1.720 | 30 | 4 | 0,72 m |
| `spider-ash` | `spider` | Ceniza (`Desierto de Ceniza`) | `arachnid` | 0,82 | 1.720 | 30 | 5 | 0,79 m |
| `golem-frost` | `golem` | Escarcha (`Cumbres Heladas`) | `heavy` | 1,28 | 1.436 | 26 | 3 | 2,44 m |
| `golem-abyss` | `golem` | Abismo (`Abismo Infernal`) | `heavy` | 1,32 | 1.452 | 26 | 3 | 2,39 m |

### 3. NPC y gigantes Tharun (2)

No jugables; escala ~3× respecto a un humano adulto (~5,35–5,55 m al cráneo; 7,11–7,79 m incluyendo vara/alabarda):

| ID | Facción / Ref. | Rig | Escala | Triángulos | Mallas | Materiales | Altura visor |
|---|---|---|---:|---:|---:|---:|---:|
| `tharun-civil` | `FAC-017` (`NPC-020/022`) | `biped` | 2,95 | 1.860 | 33 | 6 | 7,11 m |
| `tharun-corona` | `FAC-018` (`NPC-021`) | `heavy` | 3,05 | 2.024 | 36 | 6 | 7,79 m |

## Convenciones técnicas, escala y animación

- **Sistema de coordenadas y escala:** unidades de motor con pivote al suelo (`y = 0`), `+X` hacia adelante, `+Y` arriba. Exportación glTF 2.0 en metros con factor `0.0625` (`1/16` m por unidad).
- **Jerarquías y rigs (`RIG_JOINTS`):** `biped` / `heavy` (14 juntas), `floating` (10 juntas: `torso`, `head`, `armR/L`, `forearmR/L`, `handR/L`, `skirt`, `halo`), `arachnid` (13 juntas: `torso`, `head`, `abdomen`, `fangR/L`, `legR1..4`, `legL1..4`), `dragon` (12 juntas: `torso`, `neck`, `head`, `jaw`, `wingR/L`, `tail1/2`, `legR/L`, `armR/L`).
- **Materiales:** paletas oscuras medievales/góticas en hexadecimal `#rrggbb` compartidas mediante `createModelFactory` (máximo 6 `BufferGeometry` base compartidas de `geometry.mjs`).
- **Clips (`CREATURE_CLIPS`):** `idle` (2,0 s, loop), `walk` (0,9 s, loop), `attack` (0,5 s), `hit` (0,35 s) y `defeat` (0,9 s). Total exportado: **75 animaciones** (`15 × 5`) con 17 muestras por clip en rotación cuaternión (`LINEAR`).

## Archivos creados y modificados

- **Creados:** `js/models-v2/creatures.mjs`, `assets/models-v2/creatures.gltf` (398.522 bytes), `tests/models-v2/creatures.test.mjs`, `docs/ARPG-008C2.md`.
- **Modificados:** `js/models-v2/animation.mjs`, `js/models-v2/runtime.mjs`, `tools/models-v2/export.mjs`, `model-lab/index.html`, `model-lab/app.mjs`, `docs/HANDOFF.md`, `docs/TASKS.md`.

## Reproducir y verificar

```sh
node tools/models-v2/export.mjs creatures
node --test tests/models-v2/creatures.test.mjs
python -m http.server 8123 --bind 127.0.0.1
# Abrir http://127.0.0.1:8123/model-lab/
```

## Pruebas ejecutadas y resultados

1. **Exportación glTF (`node tools/models-v2/export.mjs creatures`):** aprobada (`assets/models-v2/creatures.gltf`, 15 modelos, 398.522 bytes).
2. **Suite de criaturas (`node --test tests/models-v2/creatures.test.mjs` en Node `v26.14.0`):** **5/5 aprobadas** (148 ms): contratos `BOSSES`/`EN3`/Tharun 3×, geometría/juntas/presupuesto de los 15 modelos, 5 clips × 4 rigs con cuaterniones unitarios, compartición de recursos en `runtime.mjs` y validez binaria/estructural de `creatures.gltf` (75 animaciones).
3. **Inspección visual en navegador (`http://127.0.0.1:8123/model-lab/`):**
   - **Escritorio (`1280×800`):** cargados los 5 jefes, 8 variantes enemigas y 2 Tharun con `#status = "Modelo listo"`, cambio fluido de los 5 clips, 0 errores de consola y sin desbordamiento horizontal (`maxRight=1101`, `viewport=1280`).
   - **Móvil (`390×844`):** verificados `matriarca-arana` y `tharun-civil` con `#status = "Modelo listo"`, 0 errores de consola y sin desbordamiento horizontal (`maxRight=363`, `viewport=390`).
   - **Captura verificada:** `final_step_12.png` (vista móvil `390×844` de `Tharun Civil (Consejo)`).
4. **Nota sobre pruebas previas en Windows:** al ejecutar `tests/models-v2/models.test.mjs` de 008C1 sobre checkout CRLF de Windows, dos aserciones sensibles a `\n` (`collection.gltf` y regex de `import` en `game-bridge.mjs`) fallaron por fin de línea `\r\n`; las 6 pruebas restantes de `models.test.mjs` pasaron. No se modificó `models.test.mjs`.

## Limitaciones

- Piezas rígidas articuladas sin deformación de piel (*skinning*) ni texturas externas.
- Las láminas ortográficas de `tools/models-v2/contact-sheet.py` no se regeneraron porque `PIL`/`numpy` no están instalados en el entorno Python local (no se instalaron dependencias).
- El conteo de *draw calls* por malla individual (26–49 mallas por modelo) es aceptable para jefes/Tharun aislados, pero en hordas grandes conviene evaluar *instancing* o fusión por material antes de activar en combate.

## Propuesta de integración posterior

Cuando el propietario apruebe esta colección:
1. Extender `js/models-v2/game-bridge.mjs` (opt-in `?models=1`) para envolver `mkEn` y `NP` (Tharun) mapeando `BOSSES`, `e.ty` + bioma actual (`Q.bio`) hacia `creatureModel(id)`, manteniendo `EN3` clásico como retorno de respaldo.
2. Conectar eventos visuales de `attack`, `hit` y `defeat` sin alterar `hurt`, `kill`, `bossTick`, colisiones ni `S`.
3. Medir FPS y *draw calls* en horda real con GPU nativa antes de activar por defecto.
