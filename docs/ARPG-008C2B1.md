# ARPG-008C2B.1 — Pipeline Blender 5.3 y Guerrero de referencia (v3)

## 1. Base de trabajo y alcance

- **Base verificada:** `main@2d8f07a` (con PR #26 — biblia narrativa de Edran — y PR #28 — modelos 3D de enemigos/jefes/NPC — integrados).
- **Rama independiente:** `feat/arpg-008c2b1-warrior-pipeline`.
- **Alcance exclusivo:** Etapa `008C2B.1` — arquitectura reproducible de Blender 5.3 (`tools/blender-v3/`), reconstrucción del personaje de referencia **Guerrero de Edran** (`guerrero_v3`, inspirado en la tradición de *guardia de convoyes y escuelas de armas* de [09-clases-y-equipo.md](world/catalogos/09-clases-y-equipo.md)), cargador glTF 2.0 / GLB nativo sin dependencias para Three.js r128 y actualización del laboratorio visual (`model-lab/`).
- **Restricciones preservadas:** sin cambios en `js/main.js`, `js/boot.js`, `index.html`, `legacy/`, guardados, Balance 2.0, Loot 2.0, Atlas de pasivas, modelos anteriores (`008C1` y `008C2`) ni canon narrativo. No se instalaron dependencias externas ni se cambió la versión de Three.js (`r128`).

---

## 2. Pipeline reproducible de Blender 5.3 (`tools/blender-v3/`)

Ejecutado con `Blender 5.3.0` (`E:\Steam\steamapps\common\Blender\blender.exe`) en modo headless (`--background`):

| Módulo | Responsabilidad |
|---|---|
| `tools/blender-v3/conventions.py` | Escala métrica real (`1 u = 1 m`, estatura humana `1,84 m`, pivote al suelo `Z = 0`, frente `-Y` en Blender → `+Z` en glTF Y-up, `16 u/m` respecto al motor), presupuestos LOD0, contrato de 37 huesos de deformación y 8 sockets modulares. |
| `tools/blender-v3/geometry.py` | Modelado orgánico por secciones continuas (`add_loft`, `add_limb_tube`), escultura anatómica facial (`add_sculpted_head`: cráneo, arco superciliar, cuencas orbitales, pómulos, puente nasal/fosas, labios, mandíbula, orejas, globos oculares, párpados, cejas, cabello y barba), placas curvas biseladas (`add_curved_plate`) y remaches con coordenadas UV generadas por cara. |
| `tools/blender-v3/textures.py` | Síntesis procedural en NumPy (`512×512`, `256×256` en ojos) de **21 mapas PBR originales** (`BaseColor` sRGB, `Normal` espacio tangente y `ORM` empacado `R=AO / G=Roughness / B=Metallic`) para 7 superficies: acero forjado, bronce envejecido, cuero curtido, tela acolchada carmesí, piel curtida, cabello/barba y globo ocular (esclerótica + iris avellana + pupila). |
| `tools/blender-v3/materials.py` | Grafo `Principled BSDF` + `SeparateColor` (ORM) + `glTF Material Output` (Occlusion) + `NormalMap` compatible con el exportador glTF 2.0 de Blender 5.3 y `MeshStandardMaterial` de Three.js r128. |
| `tools/blender-v3/armature.py` | Esqueleto humanoide real de **37 huesos deformables** (`pelvis`, `spine_01/02`, `chest`, `neck`, `head`, `jaw`, clavículas, brazos, antebrazos, manos, 6 huesos de dedos por mano, muslos, espinillas, pies, dedos del pie y 2 huesos secundarios `cloak_01/02`), **4 controles IK** editables en `.blend` (`ik_foot_L/R`, `ik_hand_L/R`, `use_deform = False`) y **8 sockets modulares** (`socket_head`, `socket_chest`, `socket_shoulder_L/R`, `socket_hand_R/L`, `socket_back`, `socket_waist`). |
| `tools/blender-v3/skinning.py` | Pintura de pesos suave por distancia a cápsulas con aislamiento anatómico por región (evita arrastre entre brazos, escarcelas de cadera y piernas), tope estricto de 4 influencias por vértice, normalización `sum = 1.0`, enlace rígido para casco/mandoble/escudo y validación automática. |
| `tools/blender-v3/animations.py` | Biblioteca de **6 animaciones esqueléticas** exportadas como pistas NLA (`idle`, `walk`, `run`, `attack`, `hit`, `defeat`) con transferencia de peso, anticipación, *follow-through*, agarre articulado de dedos y movimiento secundario de capa. |
| `tools/blender-v3/warrior.py` | Ensamblaje del personaje de referencia en **6 mallas modulares** (`mesh_body_organic`, `mesh_armor_plate`, `mesh_cloak_fabric`, `eq_helmet`, `eq_weapon_mandoble`, `eq_shield`). |
| `tools/blender-v3/exporter.py` | Empaquetado y guardado del `.blend` editable, exportación `.glb`, 4 renders de inspección EEVEE y reporte JSON (`warrior_reference.meta.json`). |
| `tools/blender-v3/build_warrior.py` | Punto de entrada único reproducible por CLI. |

---

## 3. Iteraciones visuales realizadas

Se ejecutaron **3 iteraciones visuales** inspeccionando renders EEVEE en 4 ángulos (frontal, isométrico 3/4, primer plano de rostro y espalda) antes de integrar al visor:

1. **Iteración 1 (`15.430` tris):** validó silueta general, armadura, capa y mandoble, pero detectó 6 defectos visuales críticos: cuello excesivamente largo, ojos tipo botón negro sin párpados ni iris, bandas onduladas tipo cebra en el acero, penetración de la placa dorsal sobre la capa, umbo del escudo sobredimensionado y hombreras abiertas arriba.
2. **Iteración 2 (`15.814` tris):** corrigió proporciones de cuello (`Z = 1,655 m`) + gorguera alta, incorporó textura ocular realista (`esclerótica + iris avellana + pupila`) + párpados esculpidos + bigote/cejas severas, eliminó las bandas del acero por forja martillada real, cerró las hombreras en cúpula + coderas, aplanó el umbo con cruz heráldica en bronce y agregó manto de cuero superior eliminando toda penetración dorsal. Al inspeccionar la pose de reposo detectó un fallo de skinning: 4 vértices externos de las escarcelas de cadera quedaban atrapados por el umbral de los brazos.
3. **Iteración 3 (`15.814` tris, candidata actual):** ajustó la partición anatómica de `skinning.py` aislando estrictamente las escarcelas a pelvis/muslo y añadió flexión de dedos alrededor de la empuñadura del mandoble. Resultado limpio sin artefactos en los 4 ángulos y verificado en Three.js r128 WebGL.

### Capturas generadas e incluidas en el repositorio

- [Comparativa WebGL lado a lado v3 vs v1 (móvil `390×844`, misma cámara e iluminación)](../assets/models-v3/renders/webgl_compare_v3_vs_v1_mobile.png)
- [Blender EEVEE — Vista frontal](../assets/models-v3/renders/blender_front.png)
- [Blender EEVEE — Vista isométrica 3/4](../assets/models-v3/renders/blender_iso.png)
- [Blender EEVEE — Primer plano de rostro y materiales PBR](../assets/models-v3/renders/blender_closeup_face.png)
- [Blender EEVEE — Vista posterior (capa y manto)](../assets/models-v3/renders/blender_back.png)

---

## 4. Comparativa técnica y rendimiento WebGL (`model-lab/`)

Para mantener compatibilidad total con **Three.js r128** sin añadir CDNs ni dependencias externas (incluso en entornos offline con `THREE_R128_PATH`), se desarrolló [glb-loader.mjs](../js/models-v2/glb-loader.mjs): decodifica GLB binario, texturas PNG embebidas, `MeshStandardMaterial` PBR (`map`, `normalMap`, `roughnessMap`, `metalnessMap`, `aoMap` con `uv2`), `SkinnedMesh` + `Skeleton` (`inverseBindMatrices`), `AnimationClip`/`AnimationMixer`, sockets y equipo modular. En `model-lab/app.mjs` se añadió un entorno procedural `PMREMGenerator` para reflejos metálicos realistas.

### Guerrero v3 (008C2B.1) vs Guerrero v1 (008C1)

| Métrica | Guerrero v1 (008C1) | Guerrero v3 (008C2B.1) | Diferencia |
|---|---:|---:|---|
| Triángulos | 2.504 | **15.814** | 6,3× detalle orgánico y armadura |
| Mallas / Primitivas | 46 bloques rígidos | **6 mallas modulares** (20 prims) | **-87% mallas**, equipo intercambiable |
| Llamadas de dibujo (1 inst. en `model-lab`) | 48 | **22** (`16` sin casco/escudo) | **-54% draw calls** |
| Materiales y texturas | 11 Lambert planos (0 texturas) | **7 PBR** (`BaseColor` + `Normal` + `ORM`, 21 PNG) | PBR real + desgaste |
| Esqueleto y deformación | 14 nodos rígidos (sin skinning) | **37 huesos deformables** + 4 IK + `JOINTS_0`/`WEIGHTS_0` | Deformación orgánica real |
| Animaciones | 5 poses procedurales | **6 clips esqueléticos NLA** (`idle`, `walk`, `run`, `attack`, `hit`, `defeat`) | Transferencia de peso + capa |
| Tamaño GLB / BLEND | — (colección glTF) | **4,62 MB** GLB (`4.845.072 B`) / editable `.blend` | Autocontenido con texturas |
| Banco multi-instancia (`?bench=8`) | ~370 llamadas estimadas | **162 llamadas de dibujo** (`126.704` tris) | Escalado `20 × N + 2` |

*(Nota: los tiempos `~10–20 ms` observados en `model-lab` corresponden al webview automatizado y no equivalen a FPS en GPU física dedicada).*

---

## 5. Pruebas ejecutadas y resultados reales

```sh
# Reconstruir desde Blender 5.3 (genera .blend, .glb, 21 PNG PBR, 4 renders y meta JSON)
"E:\Steam\steamapps\common\Blender\blender.exe" --background --python tools/blender-v3/build_warrior.py

# Sintaxis y pruebas automatizadas (Node v26.14.0)
node --check js/boot.js
node --check js/main.js
node --check js/models-v2/glb-loader.mjs
node --check model-lab/app.mjs
node --test tests/models-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs

# Inspección interactiva en laboratorio
python -m http.server 8124 --bind 127.0.0.1
# http://127.0.0.1:8124/model-lab/?category=v3&model=warrior_compare
```

- **Pipeline Blender 5.3:** aprobado (`WARRIOR_V3_BUILD_OK 4845072 bytes 15814 tris 37 bones 6 clips`, 0 vértices sin peso, error de normalización `< 1e-3`).
- **Suite `models-v2` (`tests/models-v2/*.test.mjs`):** **19/19 aprobadas** (5 nuevas en [warrior-v3.test.mjs](../tests/models-v2/warrior-v3.test.mjs) + 6 de `creatures.test.mjs` + 8 de `models.test.mjs`).
- **Suite general del proyecto (`tests/*/*.test.mjs`):** **163/163 aprobadas** (`0` fallos).
- **Verificación WebGL en navegador (`1280×800` y `390×844`):**
  - Comparativa `warrior_compare` (`72` llamadas, `18.714` tris): ambos guerreros renderizados lado a lado bajo la misma iluminación y cámara, `0` errores de consola/red y sin desbordamiento horizontal.
  - Guerrero v3 solo (`22` llamadas, `16.006` tris): 6 animaciones, cámara lenta `0,5×`, `SkeletonHelper`, marcadores de 8 sockets, modos `PBR / Arcilla / Normales`, 4 iluminaciones (`gothic`, `torch`, `moon`, `neutral`), cámara `Primer plano rostro` y activación/desactivación de casco/escudo verificados en vivo.
  - Multi-instancia `?bench=8`: `162` llamadas de dibujo y `126.704` triángulos dibujados sin errores.

---

## 6. Limitaciones y próximos pasos

- **Limitaciones actuales:**
  - El tamaño del `.glb` (`4,62 MB`) incluye 21 texturas PNG `512×512` sin compresión lossy (WebP/KTX2) ni atlas combinado; para el juego final convendrá hornear un atlas de 1–2 texturas por personaje y generar LOD1/LOD2 (`008C2B.7`), reduciendo el archivo a `< 1,5 MB` y las llamadas de dibujo de `20` a `4–6` por personaje.
  - En móvil `390×844`, el texto de métricas en la esquina superior del lienzo se superpone levemente con la cabeza del Guerrero v1 en modo comparativo cuando el zoom está al 100%.
  - El modelo v3 no está conectado al gameplay (`js/main.js`) hasta aprobación del propietario; los personajes del juego continúan intactos.
- **Próximo paso sugerido (tras aprobación de `008C2B.1`):**
  - Avanzar a **008C2B.2 (Rigs humanoides)**: reutilizar `tools/blender-v3/` (`armature.py`, `skinning.py`, `animations.py`, `materials.py`) para extender el estándar de calidad a las otras 6 clases jugables y a las variantes humanoides base.
