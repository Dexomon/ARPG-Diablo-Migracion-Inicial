# ARPG-008C1 — Taller de modelos y primer conjunto de activos 3D

## Objetivo y límites

Entrega independiente de 008B (combate). Base publicada: PR #19, main `89369c0`.
La dirección es original, medieval, de fantasía oscura, estilizada y low-poly; no es arte definitivo ni una decisión narrativa. La biblia del universo podrá redefinir rasgos, facciones, atuendos y nombres sin cambiar las interfaces del catálogo.

## Colección

| Clase | Silueta | Arma de muestra | Triángulos | Mallas |
|---|---|---|---:|---:|
| Guerrero | Coraza pesada, hombros reforzados, yelmo | Mandoble | 2504 | 46 |
| Cazador | Capucha, capa verde, equipo ligero | Arco | 2576 | 49 |
| Arcanista | Capa azul, tocado y foco de cristal | Báculo | 2600 | 47 |
| Paladín | Armadura marfil y bronce, tabardo | Maza | 2756 | 51 |
| Asesino | Máscara y protecciones asimétricas | Garras | 3016 | 53 |
| Nigromante | Túnica, capucha y ribetes óseos | Guadaña | 2936 | 52 |
| Monje | Ropa ocre, banda y protectores de mano | Nudillos | 2588 | 44 |

11 armas, 4 accesorios (escudo, carcaj, orbe, daga secundaria), cinco tintes (incluido el original). Compatibilidad de clases según las bases de Loot 2.0; accesorios y restricción de martillo a dos manos según el motor clásico. Cinco clips por personaje: reposo, marcha, ataque (familia cuerpo a cuerpo, arco o foco), esquiva, derrota. Los movimientos son visuales. No se han añadido efectos jugables ni ventanas de daño.

Láminas generadas por rasterización ortográfica del glTF, no dibujos conceptuales ni capturas WebGL:
- [Personajes](../assets/models-v2/characters.png)
- [Equipamiento](../assets/models-v2/equipment.png)
- [Colección glTF 2.0](../assets/models-v2/collection.gltf)

## Arquitectura y revisión

- `js/models-v2/catalog.mjs`: descriptores jerárquicos, materiales, compatibilidad y personalización.
- `geometry.mjs`: seis topologías reutilizables, caras de normales planas.
- `animation.mjs`: poses Euler XYZ y conversión a cuaternión; 14 juntas de piezas rígidas. NO es un rig con pesos de piel ni un sistema de animación física.
- `runtime.mjs`: reutiliza geometrías/materiales, crea instancias independientes y aplica poses.
- `game-bridge.mjs`: envoltura visual de `mkPl` y `animate3`, activada **sólo** con `?models=1`. Respeta el equipo clásico efectivo y los colores guardados; los tintes tienen prioridad sobre la ropa. Usa pose visual del arma actual; los compañeros conservan su lógica y no reciben un ciclo animado separado. La versión clásica queda como retorno ante clase/equipo incompatible. Sin escritura en C, S, daño, colisiones, recompensas, inventario o partidas. Los dos perfiles de partida siguen separados. El equipo experimental de Loot 2.0 no se convierte implícitamente en equipo clásico.
- `model-lab/`: visor externo de producción, no un menú adicional del juego; cámara orbital, zoom, aristas, selección compatible, tintes, cinco clips y descarga de colección. Funciona con Three.js r128, el mismo CDN del juego.
- `tools/models-v2/export.mjs`: glTF 2.0 autocontenido (buffer embebido), escala 1/16 m por unidad del motor, +X hacia adelante, +Y arriba. 22 modelos, 35 animaciones con 17 muestras por clip de personaje. No requiere Blender, paquetes de Node ni generadores externos. El visor y el exportador comparten descriptores y poses, no dependen de cargar el glTF en el mundo.

## Reproducir

Desde la raíz, servir HTTP (los módulos ES requieren servidor):
```sh
python -m http.server 8000
```
- `http://localhost:8000/model-lab/`: taller independiente.
- `http://localhost:8000/index.html?models=1`: prueba de modelos en juego clásico.
- `http://localhost:8000/index.html?loot2=1&models=1`: prueba visual en perfil Loot 2.0.
- Sin parámetro, los personajes del juego no cambian. `?safe2d=1&models=1` no activa el puente.
- Importe el glTF a un editor que soporte glTF. También se puede exportar un único activo:
```sh
node tools/models-v2/export.mjs
node tools/models-v2/export.mjs character:guerrero /tmp/guerrero.gltf
node tools/models-v2/export.mjs weapon:arco /tmp/arco.gltf
python tools/models-v2/contact-sheet.py
node --test tests/models-v2/models.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
python tools/models-v2/smoke.py
```
Las láminas requieren Pillow/NumPy, el smoke requiere Playwright/Chromium y acceso al CDN o `THREE_R128_PATH`.

## Verificaciones

- Suite completa de Node v24.22.3: **122/122 aprobadas** (24,3 s); 8 pruebas nuevas: correspondencia 7/11/4, 245 combinaciones válidas de clase/arma/accesorio/tinte, rechazo de incompatibles, colores, 6 mallas base y normales exteriores, poses normalizadas, recursos compartidos, glTF reproducible con jerarquías/buffers/canales comprobados, integración del puente con globales simulados.
- Inspección visual de las dos láminas renderizadas por CPU desde el glTF.
- Smoke de PC/móvil preparado y ejecutado hasta el arranque: **bloqueado** porque el ejecutable `/usr/lib/chromium/chromium` no existe en el entorno. No se afirma haber evaluado WebGL, FPS, tacto o capturas del juego real.
- No se añadieron dependencias ni se modificó `js/main.js`, `index.html`, balance, loot o guardados.
- Antes de activar por defecto: ejecutar smoke en navegador real; revisar pose, cámara, equipamiento y lectura a escala jugable en PC y móvil, coste de draw calls y pérdidas de contexto. Esta primera colección prioriza siluetas y una base editable, no texturas detalladas, deformación de piel, animaciones faciales ni agarres de dos manos precisos.

## Siguiente entrega sugerida

008C2: criaturas y enemigos originales (familias, jefes y NPC), después de aprobar estas siluetas. Refinar articulación, agarres y materiales con la biblia; no modificar la narrativa ni las tablas de enemigos sin otra tarea aprobada.

## Revisión del PR #21 después de #20

La combinación sobre `0796f0b` pasó 133/133 pruebas Node. En Chromium 156 con Three.js r128 local y SwiftShader pasaron gameplay, presentación, revisión de guardados y taller. El smoke del taller leía `S.cls` durante la recarga que provoca crear un personaje. Se reprodujo la excepción y se corrigió la espera de inicialización. El taller recorrió siete personajes, cinco clips, once armas y cuatro accesorios en 1280×800 y 390×844. El juego cargó los siete modelos en ambos perfiles experimentales. La escena de prueba confirmó impacto de autoataque y recarga de esquiva con y sin modelos alternativos. El guardado clásico y el experimental importaron partidas previas; se comprobaron recarga, Hardcore y recuperación WebGL.

En el Refugio a 1024×768, se descartaron diez cuadros iniciales y se midieron treinta intervalos de requestAnimationFrame por modo:

| Modo | Mediana ms | P95 ms | Llamadas de dibujo | Triángulos |
|---|---:|---:|---:|---:|
| Clásico | 100,0 | 125,8 | 121 | 17.042 |
| Clásico con modelos | 66,7 | 135,0 | 136 | 13.702 |
| Loot 2.0 con modelos | 66,7 | 83,4 | 136 | 13.722 |

Repetir con `THREE_R128_PATH=/ruta/three.min.js python tools/models-v2/profile.py`. El renderizador por software, la escena generada y la muestra breve limitan la comparación de tiempos. La previsualización permanece opcional. Pendientes GPU nativa, hordas, teléfono y mando físicos.
