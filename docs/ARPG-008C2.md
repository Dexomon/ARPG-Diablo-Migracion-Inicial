# ARPG-008C2 — Primera colección de enemigos, jefes y NPC 3D

## Objetivo y límites

Entrega independiente sobre `main@5b748e8` (rama `feat/arpg-008c2-enemy-models`, PR #28), reutilizando el taller `js/models-v2/` de [ARPG-008C1](ARPG-008C1.md) y consultando sin merge la biblia candidata de `origin/docs/arpg-world-001` (`04-gigantes-tharun.md`, `06-bosses-y-revelaciones.md`).

- **Sin cambios en motor o gameplay:** `js/main.js`, `index.html`, `legacy/`, `docs/world/`, Balance 2.0, Loot 2.0, guardados y árbol de habilidades permanecen intactos.
- **Previsualización aislada:** los 15 modelos nuevos se inspeccionan en `model-lab/` y se exportan a `assets/models-v2/creatures.gltf`. No están activados en el juego ni se regeneraron innecesariamente activos previos (`collection.gltf`, `characters.png`, `equipment.png`).

## Inventario de modelos (15 activos)

### 1. Jefes (5)

Conservan los identificadores efectivos `BOSSES` e índices `0..4` de `js/main.js`.

| ID | `gameId` (`BOSSES`) | Lore | Bioma | Rig | Escala | Triángulos | Mallas | Materiales | Altura (reposo) |
|---|---|---|---:|---|---:|---:|---:|---:|---:|
| `rey-esqueleto` | `Rey Esqueleto` | BO-001 | Bosque Maldito | `heavy` | 1,38 | 2.584 | 49 | 10 | 2,65 m |
| `matriarca-arana` | `Matriarca Araña` | BO-002 | Desierto de Ceniza | `arachnid` | 1,45 | 1.720 | 30 | 5 | 1,48 m |
| `coloso-magma` | `Coloso de Magma` | BO-003 | Cumbres Heladas | `heavy` | 1,62 | 1.500 | 28 | 5 | 3,08 m |
| `senor-vacio` | `Señor del Vacío` | BO-004 | Ciudadela Caída | `floating` | 1,42 | 1.372 | 29 | 5 | 2,96 m |
| `dragon-ancestral` | `Dragón Ancestral` | BO-005 | Abismo Infernal | `dragon` | 1,50 | 1.908 | 34 | 5 | 2,54 m |

### 2. Enemigos comunes (4 familias × 2 variantes = 8)

Familias existentes en `EN3` de `js/main.js` (`skeleton`, `goblin`, `spider`, `golem`) con variantes coherentes por hábitat (`BIO`):

| ID | Familia (`EN3`) | Variante / Bioma | Rig | Escala | Triángulos | Mallas | Materiales | Altura (reposo) |
|---|---|---|---|---:|---:|---:|---:|---:|
| `skeleton-crypt` | `skeleton` | Cripta (`Bosque Maldito`) | `biped` | 0,92 | 1.948 | 33 | 6 | 1,54 m |
| `skeleton-citadel` | `skeleton` | Ciudadela (`Ciudadela Caída`) | `biped` | 0,96 | 1.992 | 34 | 7 | 1,90 m |
| `goblin-forest` | `goblin` | Bosque (`Bosque Maldito`) | `biped` | 0,76 | 1.788 | 32 | 6 | 1,29 m |
| `goblin-ash` | `goblin` | Ceniza (`Desierto de Ceniza`) | `biped` | 0,78 | 1.872 | 32 | 7 | 1,26 m |
| `spider-cave` | `spider` | Caverna (`Bosque Maldito`) | `arachnid` | 0,75 | 1.720 | 30 | 4 | 0,72 m |
| `spider-ash` | `spider` | Ceniza (`Desierto de Ceniza`) | `arachnid` | 0,82 | 1.720 | 30 | 5 | 0,79 m |
| `golem-frost` | `golem` | Escarcha (`Cumbres Heladas`) | `heavy` | 1,28 | 1.436 | 26 | 3 | 2,44 m |
| `golem-abyss` | `golem` | Abismo (`Abismo Infernal`) | `heavy` | 1,32 | 1.452 | 26 | 3 | 2,39 m |

### 3. NPC y gigantes Tharun (2)

No jugables; escala ~3× respecto a un humano adulto (~5,35–5,55 m al cráneo; 6,55–7,15 m en reposo hasta la punta de la vara/alabarda):

| ID | Facción / Ref. | Rig | Escala | Triángulos | Mallas | Materiales | Altura (reposo) |
|---|---|---|---:|---:|---:|---:|---:|
| `tharun-civil` | `FAC-017` (`NPC-020/022`) | `biped` | 2,95 | 1.860 | 33 | 6 | 6,55 m |
| `tharun-corona` | `FAC-018` (`NPC-021`) | `heavy` | 3,05 | 2.024 | 36 | 6 | 7,15 m |

## Convenciones técnicas, escala y animación

- **Sistema de coordenadas y escala:** unidades de motor con pivote al suelo (`y = 0`), `+X` hacia adelante, `+Y` arriba. Exportación glTF 2.0 en metros con factor `0.0625` (`1/16` m por unidad).
- **Jerarquías y rigs (`RIG_JOINTS`):** `biped` / `heavy` (14 juntas), `floating` (10 juntas: `torso`, `head`, `armR/L`, `forearmR/L`, `handR/L`, `skirt`, `halo`), `arachnid` (13 juntas: `torso`, `head`, `abdomen`, `fangR/L`, `legR1..4`, `legL1..4`), `dragon` (12 juntas: `torso`, `neck`, `head`, `jaw`, `wingR/L`, `tail1/2`, `legR/L`, `armR/L`).
- **Materiales:** paletas oscuras medievales/góticas en hexadecimal `#rrggbb` compartidas mediante `createModelFactory` (máximo 6 `BufferGeometry` base compartidas de `geometry.mjs`).
- **Clips (`CREATURE_CLIPS`):** `idle` (2,0 s, loop), `walk` (0,9 s, loop), `attack` (0,5 s), `hit` (0,35 s) y `defeat` (0,9 s). Total exportado: **75 animaciones** (`15 × 5`) con 17 muestras por clip en rotación cuaternión (`LINEAR`).

## Revisión correctiva del PR #28

1. **Comparación semántica glTF con tolerancia acotada a RGB (`tests/models-v2/gltf-compare.mjs`):**
   - La conversión sRGB→lineal `((v + 0.055) / 1.055) ** 2.4` presenta diferencias de redondeo de ~1–2 ULP (`~3.47e-18`) entre versiones de V8 (Node `v24.22.3` vs `v26.14.0`).
   - `gltfDiff` y `compareGltfAsset` aplican `COLOR_TOLERANCE = 1e-14` **únicamente** en `materials[i].pbrMetallicRoughness.baseColorFactor[0..2]`. El canal alfa (`[3]`), `metallicFactor`, `roughnessFactor`, `nodes`, `meshes`, `accessors`, `bufferViews`, `buffers[0].uri`, `animations`, `scenes` y `asset` mantienen comparación exacta (`Object.is` tras serialización JSON).
2. **Normalización CRLF en Windows:**
   - `.gitattributes` declara `*.mjs text eol=lf` y `*.gltf text eol=lf` para evitar conversiones `CRLF` en checkouts futuros con `core.autocrlf=true`.
   - `readText` y `compareGltfAsset` normalizan `\r\n` a `\n` y `tests/models-v2/models.test.mjs` admite `\r?\n` al extraer `import` de `game-bridge.mjs`, corrigiendo los 2 fallos previos de Windows sin regenerar `collection.gltf` ni `creatures.gltf`.
3. **Plano lejano ortográfico (`cam.far`) y telemetría WebGL en `model-lab/`:**
   - Se corrigió el recorte del plano lejano (`cam.far = 250` → `Math.max(400, dist + framing.r * 3.5)`), que antes truncaba la base de `tharun-corona` y ocultaba grillas multi-instancia.
   - Se incorporó lectura en vivo de `renderer.info.render` (`#perf`) y parámetro de banco `?bench=N` (`1..64`) exclusivo del laboratorio.

## Coste de renderizado WebGL medido (`model-lab/`)

En `model-lab/`, la escena suma 2 llamadas de dibujo fijas (disco pedestal de 192 triángulos + grilla `GridHelper`). Con `createModelFactory`, las geometrías base (`<= 6`) y materiales se comparten en memoria, pero cada pieza articulada (`THREE.Mesh`) emite 1 llamada de dibujo por instancia (`calls = N × mallas + 2`, `triángulos_dibujados = N × triángulos_modelo + 192`):

### 1 instancia (`1280×800`, WebGL)

| Categoría | Modelo | Llamadas de dibujo | Triángulos dibujados | Relación frente a `guerrero` (48 calls) |
|---|---|---:|---:|---:|
| Referencia 008C1 | `guerrero` | 48 | 2.696 | 1,00× |
| Jefe | `rey-esqueleto` | 51 | 2.776 | 1,06× |
| Jefe | `dragon-ancestral` | 36 | 2.100 | 0,75× |
| Jefe | `matriarca-arana` | 32 | 1.912 | 0,67× |
| Jefe | `senor-vacio` | 31 | 1.564 | 0,65× |
| Jefe | `coloso-magma` | 30 | 1.692 | 0,63× |
| Enemigo | `skeleton-citadel` / `skeleton-crypt` | 36 / 35 | 2.184 / 2.140 | 0,75× / 0,73× |
| Enemigo | `goblin-forest` / `goblin-ash` | 34 / 34 | 1.980 / 2.064 | 0,71× |
| Enemigo | `spider-cave` / `spider-ash` | 32 / 32 | 1.912 / 1.912 | 0,67× |
| Enemigo | `golem-frost` / `golem-abyss` | 28 / 28 | 1.628 / 1.644 | 0,58× |
| Tharun | `tharun-civil` / `tharun-corona` | 35 / 38 | 2.052 / 2.216 | 0,73× / 0,79× |

### Escala multi-instancia (`?bench=16` y `?bench=64`, `1280×800`)

| Escenario | Instancias | Llamadas de dibujo | Triángulos dibujados | Cuadro p50 / p95 (entorno navegador) |
|---|---:|---:|---:|---:|
| `guerrero` (control 008C1) | 16 | 693 | 37.756 | 20,0 ms / 20,1 ms |
| `rey-esqueleto` | 16 | 786 | 41.536 | 10,0 ms / 10,0 ms |
| `tharun-corona` | 16 | 578 | 32.576 | 10,0–20,0 ms |
| `dragon-ancestral` | 16 | 546 | 30.720 | 10,0 ms / 10,0 ms |
| `skeleton-crypt` | 16 | 530 | 31.360 | 20,0 ms / 20,4 ms |
| `spider-cave` | 16 | 482 | 27.712 | 20,0 ms / 20,1 ms |
| `goblin-forest` | 64 | 2.050 | 114.624 | 10,0–20,0 ms |
| `golem-frost` | 64 | 1.666 | 92.096 | 9,9 ms / 9,9 ms |

*(Los intervalos `~10–20 ms` reflejan la cadencia de `requestAnimationFrame` del webview automatizado sin GPU dedicada de juego; las llamadas de dibujo y triángulos de `renderer.info.render` son deterministas).*

## Archivos creados y modificados en la rama

- **Creados:** `js/models-v2/creatures.mjs`, `assets/models-v2/creatures.gltf` (398.522 bytes), `tests/models-v2/creatures.test.mjs`, `tests/models-v2/gltf-compare.mjs`, `docs/ARPG-008C2.md`.
- **Modificados:** `.gitattributes`, `js/models-v2/animation.mjs`, `js/models-v2/runtime.mjs`, `tools/models-v2/export.mjs`, `model-lab/index.html`, `model-lab/app.mjs`, `model-lab/style.css`, `tests/models-v2/models.test.mjs`, `docs/HANDOFF.md`, `docs/TASKS.md`.

## Reproducir y verificar

```sh
node --check js/boot.js
node --check js/main.js
node --test tests/models-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
python -m http.server 8123 --bind 127.0.0.1
# Abrir http://127.0.0.1:8123/model-lab/ y http://127.0.0.1:8123/model-lab/?bench=16
```

## Pruebas ejecutadas y resultados

1. **Sintaxis del motor (`node --check js/boot.js` y `node --check js/main.js`):** aprobadas (código 0, sin tocar ambos archivos).
2. **Suite `models-v2` (`node --test tests/models-v2/*.test.mjs` en Node `v26.14.0`):** **14/14 aprobadas** (6 en `creatures.test.mjs` + 8 en `models.test.mjs`), incluyendo validación explícita de deriva `±3.47e-18` aceptada en RGB, rechazo `> 1e-14` en RGB, rechazo exacto en alfa/nodos/buffers/accesores y tolerancia a `CRLF`.
3. **Suite general del proyecto (`node --test --test-isolation=none tests/*/*.test.mjs`):** **158/158 aprobadas** (0 fallos).
4. **Laboratorio en escritorio (`1280×800`) y móvil (`390×844`):**
   - Verificados los 15 modelos nuevos (5 jefes, 8 enemigos, 2 Tharun), ciclo de 5 clips, banco `?bench=16` y `?bench=64`, encuadre íntegro de `tharun-corona` y pedestal tras ajustar `cam.far`, 0 errores de consola/red y ausencia de desbordamiento horizontal en ambas resoluciones (`final_step_47.png`).

## Problemas pendientes y limitaciones

- **Verificación directa en Node `v24.22.3`:** en el entorno local sólo está disponible Node `v26.14.0`; la equivalencia frente a la deriva `~3.47e-18` de Node 24 está cubierta por prueba unitaria dedicada en `creatures.test.mjs` y lista para revalidarse en el entorno del revisor.
- **Láminas CPU (`tools/models-v2/contact-sheet.py`):** no ejecutadas localmente por ausencia de `PIL` y `numpy` en Python `3.14.3` (no se instalaron dependencias).
- **Coste de *draw calls* en horda densa:** con 64 enemigos articulados (`1.666–2.050` llamadas de dibujo), el crecimiento lineal `N × mallas` puede penalizar CPU/driver en dispositivos móviles reales. Antes de activar enemigos 3D en hordas del juego, se recomienda agrupar mallas estáticas por sub-junta/material o emplear `THREE.InstancedMesh` para variantes comunes.
- **Deformación:** piezas rígidas articuladas sin *skinning* ni texturas externas.

## Propuesta de integración posterior

Cuando el propietario apruebe el PR #28:
1. Extender `js/models-v2/game-bridge.mjs` (opt-in `?models=1`) comenzando por jefes (`BOSSES`) y NPC Tharun (bajo conteo simultáneo en escena: `30–51` llamadas de dibujo por entidad), manteniendo `EN3` clásico como respaldo.
2. Evaluar fusión de sub-partes rígidas por junta o `InstancedMesh` para las 4 familias de enemigos comunes antes de activarlas en hordas de 30–60 unidades.
3. Medir FPS y tiempos de cuadro en GPU física de PC y Android.
