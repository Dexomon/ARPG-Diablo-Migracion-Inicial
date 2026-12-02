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

## Revisión correctiva del PR #18

El 2 de diciembre de 2026 se verificó la integración del PR #18 en `main@8b0f7bf14f45229cf2a6f0ffb694373c47fc6c7c`. Los resultados de esta sección corresponden a su rama de correcciones. Las partidas usadas fueron descartables.

| Área | Prueba y resultado |
|---|---|
| Arranque y recuperación | Chromium 156 con SwiftShader y Three.js r128 local mostró el primer cuadro en ventanas de 1440×900 y 390×844. Al bloquear el script se mostró el error, y el diagnóstico explícito abrió en 2D. Tras perder un contexto real mediante la extensión WebGL, Reintentar recargó el juego y volvió al estado listo. Se retiró la segunda capa de carga heredada que podía interceptar la entrada en 2D. |
| Mapas y recursos | Comprobado el título de llegada y la disponibilidad de R3 para campo, cueva, regreso, dos pisos de mazmorra, fisura, mar, isla y Refugio. Se invocaron las rutas reales del motor para controlar el destino. En la auditoría anterior, los contadores tras seis viajes a la Herrería crecieron de 10 a 25 geometrías y de 4 a 19 texturas. Ahora se liberan geometría, material y textura propios de cada suelo al quitarlo. Los seis regresos dieron 10 geometrías y una textura cada uno. |
| Menús y controles | Continuar, inventario por teclado, seis apartados del panel y cierre, movimiento por teclado y joystick con entrada táctil emulada aprobados. Se verificó abrir el taller experimental y leer su aviso. La corrección muestra los avisos cuando el campo de error está vacío. |
| Compatibilidad | Se exportó una partida con 4321 de oro de cada modo en `928913b` y se importó desde Opciones en el modo correspondiente. Se recuperó el oro en ambos y la misma semilla en experimental. Se probaron creación y modelo 3D de las siete clases en cada perfil. Una baja experimental elegible se conservó con su oro tras recargar. |
| Importación y Hardcore | Un JSON vacío fue rechazado en ambos perfiles conservando el estado persistido. El importador comprueba contenedor y campos básicos, valida el subperfil experimental antes de escribir y guarda la copia anterior en la clave activa con sufijo `_before_import`. Una muerte Hardcore controlada conservó el estado terminal al recargar en ambos modos. Se verificaron Escape y el reinicio explícito posterior. |
| Contexto de recompensa | Un enemigo creado en un Tormento bloqueado conservó su inelegibilidad al regresar al mapa en Normal. Una baja nueva en una zona elegible siguió pagando. La identidad por entidad conserva también la decisión negativa. |
| Regresión automática | Node v24.22.3, 114 pruebas aprobadas, cero fallidas u omitidas. Los dos recorridos Chromium pasaron con la copia de r128 cuyo SHA-256 es `9274bbcec8d96168626c732b5d31c775aa8cfb7eaa0599bec0c175908a2c1ce2`. |

**Bloqueo y pendientes.** El recorrido con CDN directo agotó 25 segundos antes del primer cuadro. Chromium informó `net::ERR_CERT_AUTHORITY_INVALID` al solicitar cdnjs desde Cloud. Quedan pendientes el CDN en la red habitual, GPU física de PC y Android, mando físico, FPS sostenidos en hordas y una sesión natural de combate con las seis habilidades. La emulación táctil y el contador de recursos WebGL cubren recorridos concretos. Las tasas de recompensa, los parámetros de combate y la historia quedan fuera de este parche.

**Decisión.** Se recomienda integrar el parche correctivo. Para la aceptación física de 008A, abrir ambos perfiles desde un servidor local en PC y Android, probar el CDN sin interceptarlo, viajar entre las mismas zonas, mantener combate y registrar tiempos de cuadro, pérdidas de contexto y recarga de cada guardado. Estos resultados completan la referencia para 008B.

### Reproducción de la revisión

Desde la raíz, con Chromium, Python Playwright y Node disponibles:

```sh
node --test --test-isolation=none tests/*/*.test.mjs
THREE_R128_PATH=/ruta/three.min.js python tools/presentation/smoke.py
THREE_R128_PATH=/ruta/three.min.js ARPG_PREVIOUS_ROOT=/ruta/checkout-928913b python tools/presentation/review-smoke.py
```

La última variable indica el checkout anterior usado para generar los guardados de prueba. Al omitirla se ejecutan las regresiones del checkout actual.
