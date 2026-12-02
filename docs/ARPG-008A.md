# ARPG-008A — Primera renovación de presentación 3D

Base: main `928913b44e82c65d66ab8cebbeccc3c97adbb789` (PR #17 integrado). Rama: `feat/arpg-008a-3d-presentation`.

## Decisión y alcance

El propietario cambia la prioridad hacia un juego tridimensional y una experiencia de exploración/combate, con menos menús. Se inicia un corte reversible, no una sustitución completa del motor. El 3D es la única presentación normal. Se conserva temporalmente el renderer 2D en la URL explícita `?safe2d=1` para diagnóstico; se retirará cuando se compruebe la estabilidad de 3D. Canvas 2D sigue siendo una superficie de HUD, indicadores y efectos, no una opción de render del mundo normal.

- Arranque: pantalla visible hasta el primer cuadro 3D, error y reintento ante CDN/WebGL ausentes o pérdida de contexto; espera máxima informativa de 15 s. No se modifica el flag antiguo almacenado ni se borra el guardado para recuperar WebGL. La simulación no avanza sin renderer en modo normal.
- Interfaz: partir de los paneles reales, agrupar las siete clases en «Nueva aventura», administrador y prototipos en «Desarrollo y pruebas», y las operaciones secundarias de pausa en «Sesión». Unificar la navegación de personaje, mochila, talentos, misiones, mapa y códice. Se preservan las operaciones de NPC, los paneles contextuales, controles táctiles y teclado.
- Transición: título del destino real al finalizar el cambio de escena, fundido visual breve (sin porcentaje ficticio, sin alterar cronómetros de combate ni duplicar entradas anidadas). No implementa streaming asíncrono: la carga del motor aún es sincrónica. Respeta preferencia de movimiento reducido.
- Escena: paleta de luz ambiental/direccional, marco y escala visual, anillos y runas de portal con tres meshes reutilizando geometrías/materiales existentes. No modifica colisiones, volumen del mapa ni destinos.
- La rama no elimina la economía clásica, guardados, compatibilidad de las siete clases, ni el perfil experimental `?loot2=1` de 007I1. No se reemplazan modelos de personajes ni se modifican estadísticas/recompensas. No se introducen dependencias ni assets externos nuevos.

## Evidencia de verificación

- Node: `node --test tests/balance-v2/*.test.mjs tests/game-v2/*.test.mjs tests/presentation/*.test.mjs`: 114/114 aprobadas (108 previas y 6 nuevas).
- `node --check js/main.js`, `node --check js/boot.js`, `node --check js/presentation/main.mjs`, `git diff --check`: aprobados.
- `python tools/presentation/smoke.py`: bloqueado antes de abrir el navegador; Chromium devuelve 127 porque falta `/usr/lib/chromium/chromium`. No hay evidencia visual ni medición FPS de esta entrega. No se debe presentar como prueba jugable aprobada.

## Revisión para Codex antes de integrar a main

Revisar el diff de la rama con especial atención al bucle y al orden de los wrappers; ejecutar la suite y el smoke:

```sh
node --test tests/balance-v2/*.test.mjs tests/game-v2/*.test.mjs tests/presentation/*.test.mjs
# Python con Playwright ya instalado y una ruta válida de Chromium.
CHROMIUM_PATH=/ruta/a/chromium python tools/presentation/smoke.py
# Opcional: THREE_R128_PATH=/ruta/a/three.min.js oficial para simular CDN offline.
```

Después, abrir el juego en PC y celular con WebGL real, en una partida descartable, y registrar capturas, consola y FPS:

1. Verificar arranque CDN real, primera imagen, errores de red, pérdida de contexto y reintento. Ni teclado ni ratón deben provocar acciones en el mundo mientras la carga bloquea la escena.
2. Continuar, crear un personaje descartable de cada clase, guardar, recargar y comprobar perfil clásico y `?loot2=1` por separado. Verificar compatibilidad con un guardado previo.
3. Abrir y cerrar pausa, los seis apartados del panel, NPC/mercader/herrero y taller experimental. Comprobar navegación por teclado, toque y foco sin duplicaciones ni desbordes.
4. Viajar por puerta Refugio → bosque → cueva → Refugio; probar otro piso de mazmorra, una fisura y mar/islas. Confirmar una transición por llegada efectiva y que el texto no oculte peligros durante demasiado tiempo.
5. Combate real: movimiento, autoataque, seis skills, daño, curación, enemigos, recompensas, persistencia y Loot 2.0. Medir FPS y tiempos de carga comparando con main; verificar que los tres meshes adicionales por puerta no causen regresión relevante.
6. Revisar acceso diagnosticado explícitamente (no visible como opción de gráficos). Si el 3D falla, corregir antes de eliminar código 2D; no habilitar auto-fallback sin decisión del propietario.

Mantener el PR en revisión hasta completar los casos bloqueantes. No sustituir todavía el motor en main sin arranque probado.

## Siguiente secuencia propuesta

| Entrega | Objetivo verificable |
|---|---|
| ARPG-008B | Vertical slice: movimiento y seguimiento de cámara; respuesta de ataques, telegraph enemigo, impacto, feedback/hitstop visual, esquiva a definir y controles PC/táctil. Un personaje, dos arquetipos de enemigo, una zona. |
| ARPG-008C | Pipeline de arte original: glTF, rig, animaciones idle/marcha/ataque/muerte, materiales y presupuesto de polígonos/texturas; ampliar a las siete clases. |
| ARPG-008D | Refugio y una zona exterior con caminos reconocibles, interiores, iluminación, portal, mapa y transición de escena auténtica. |
| ARPG-008E | HUD y navegación definitivos: inventario, personaje, habilidades y mapa indispensables; sistemas de fabricación ubicados en el mundo y herramientas de diagnóstico fuera de la interfaz normal. |
| ARPG-008F | Integración y pruebas de Balance/Loot 2.0 como autoridad única del combate/equipo/economía (continuación de 007I2), migración de guardados especificada y medida. |

Paralelo de diseño narrativo: [brief para la biblia de mundo](WORLD_BIBLE_BRIEF.md), sin convertir todavía nombres de prueba en canon.
