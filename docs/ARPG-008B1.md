# ARPG-008B1 — Lectura del combate y controles

Base GitHub: `main@89369c0d1f49ec1f29a540a1e77b7e73856347e3` (PR #19 integrado). Rama: `feat/arpg-008b-combat-readability`.

## Objetivo

Primer corte de 008B, centrado en la respuesta y comprensión del combate, antes de modificar hitboxes, IA o el balance. No define canon narrativo; los nombres permanecen provisionales. Se preservan los resultados de 008A y sus correcciones del PR #19.

## Cambios

- El botón de esquiva existente invoca la misma operación `roll()` que teclado/mando, incluso si se reasigna su tecla. Muestra el enfriamiento real de `C.rc`, redondeado hacia arriba a décimas, y sólo admite acciones mientras están disponibles. Una esquiva válida agrega una inclinación visual limitada a 220 ms; no interpola la posición, ni modifica duración, distancia o invulnerabilidad.
- Se bloquean habilidades y esquivas mientras el personaje está muerto, la partida pausada, la página oculta/sin foco o el renderizador no está listo. Una esquiva rechazada por enfriamiento no cancela la canalización por el wrapper antiguo. Se conservan las teclas de apertura/cierre de menús y el remapeo. Se sueltan teclas, objetivo de movimiento y joystick al entrar/salir de pausa, cambiar de encuentro/zona, perder foco, desconectar mando o perder captura de puntero activa. El motor conserva su propia gestión de canalizaciones.
- Una referencia fijada a un enemigo muerto o ausente de la lista de enemigos actual se elimina; las reglas existentes de prioridad y selección permanecen. Anillo de objetivo visible con contraste según alcance de autoataque original y grosor para fijación manual.
- Las áreas dañinas pendientes de `TG` reciben un borde discontinuo de alto contraste y arco de progreso basado en el temporizador simulado. Si el personaje está dentro del radio real, el HUD indica que debe salir y el tiempo restante. Los efectos aliados/cosméticos (`fx`) no se confunden con peligro. Se limita el dibujo a 24 áreas prioritarias por cuadro, descartando las que quedan fuera del viewport. El primer valor observado de t es la referencia del arco; el número siempre corresponde a t real. No se modifica el daño, tiempo, radio o IA de ningún ataque. Esta capa complementa las señales existentes.
- Respeta la preferencia de movimiento reducido para la inclinación nueva y la sacudida visual existente. El canvas sigue siendo la superficie de HUD sobre 3D; no se reactiva el renderer de mundo 2D.
- Módulos nuevos `js/gameplay-v2/combat.mjs` (funciones puras) y `bridge.mjs` (integración posterior a 008A y 007I1). No se agrega dependencia, ni geometría/material/textura nueva. El diagnóstico explícito 2D mantiene los controles anteriores.

## Límites

No sustituye el movimiento, cámara, ataque automático, colisiones ni los modelos antiguos. No implementa animación esquelética, un nuevo sistema de combate ni el balance de Loot 2.0 como autoridad. Es un paso integrado al gameplay existente, no una demo aislada. El juego sigue usando controles y cooldown del motor; no aumenta el poder de la esquiva ni cambia el guardado. No se modifican `js/main.js`, módulos de Loot/Balanced 2.0, ni `legacy/`.

## Pruebas

- Node v24.22.3: `node --test --test-isolation=none tests/*/*.test.mjs`, **125/125 aprobadas** (114 anteriores + 11 nuevas).
- Nuevas pruebas: disponibilidad de combate, enfriamiento, liberación de entradas, identidad de objetivo, proyección, temporizador y filtros de peligro, límite por cuadro, alcance, pose y preferencias de reducción, instalación del módulo real en un motor/DOM simulado, orden de carga. No representan verificación visual real.
- Sintaxis y diff verificados. Snapshot local de #19 cotejado por SHA de los 78 archivos disponibles; los archivos restantes del repositorio se conservan mediante árbol remoto base.
- `python tools/gameplay-v2/smoke.py` intentado; Chromium no inicia (exit 127, binario ausente). Pendiente navegador, PC/móvil físico, mando y mediciones visuales/FPS. El PR #19 sí verificó el arranque anterior con Chromium/SwiftShader, no este cambio.

## Pruebas de aceptación para Codex

```sh
node --test --test-isolation=none tests/*/*.test.mjs
THREE_R128_PATH=/ruta/three.min.js python tools/presentation/smoke.py
THREE_R128_PATH=/ruta/three.min.js python tools/presentation/review-smoke.py
THREE_R128_PATH=/ruta/three.min.js python tools/gameplay-v2/smoke.py
```

Probar en perfiles descartables:

1. Refugio y mapa exterior, PC y toque emulado; mantener una tecla de movimiento, entrar en diario/pausa y volver. Comprobar que no se mueva inadvertidamente ni se gaste recurso al pulsar habilidades en pausa. Probar remapeo, desenfoque, pérdida de captura y cambio de mapa; comprobar mando real si es posible.
2. Esquivar con teclado, botón táctil y mando: el indicador de recarga debe coincidir con C.rc y no duplicar activaciones. Mantener una canalización, intentar esquivar en enfriamiento y verificar que no se interrumpe por un intento rechazado. Revisar movimiento reducido.
3. Enemigo ordinario y jefe: confirma alcance y objetivo fijado, borde y temporizador de área durante el ataque, salida del radio y desaparición al expirar. Zoom mínimo/máximo, hordas, superposición HUD, pausa y cambio de escena. Registrar capturas y FPS.
4. Probar seis habilidades en las siete clases de cada perfil, recompensas naturales, recargas, y rutas de guardado y bloqueo de contexto de #19. No habilitar recompensas falsas. Confirmar que el 2D diagnóstico continúa disponible sin esta capa.
5. Recomendar merge sólo después de corregir regresiones. No ampliar a arte/canon en este PR.

## Siguiente: ARPG-008B2

Diseñar y probar movimiento y esquiva con detección continua de obstáculos, selección de objetivo y orientación, animaciones de ataque según arma, comportamiento y anticipación de dos arquetipos de enemigo y un jefe en una zona de prueba. Mantener los contratos de daño y recompensas hasta una tarea de calibración dedicada. Posteriormente 008C (pipeline de modelos/animaciones originales) y 008D (primera región). ARPG-WORLD queda reservado a Antigravity; no crear nombres definitivos mientras tanto.

## Revisión del PR #20 sobre 99dd2ec

Las 125 pruebas Node pasaron. En Chromium 156 con SwiftShader y Three.js r128 local pasaron los tres recorridos de gameplay y presentación. El teclado abre y cierra el diario durante el movimiento. El botón táctil y LB del mando estándar emulado activan la recarga real. Se probó la selección de un enemigo de la zona y el descarte de un objetivo obsoleto. Espacio sobre un botón enfocado conserva su activación nativa. Los smoke tests esperan el cierre del prólogo y la actualización del indicador de recarga.

Las siete clases activaron seis habilidades en ambos perfiles con nivel y recurso de prueba. Pasaron la importación de partidas de #17, Hardcore, nueve llegadas, seis viajes sucesivos y recuperación de contexto WebGL. Queda pendiente evaluar con personas la legibilidad en hordas, el tacto del mando y del teléfono físico, y el rendimiento con GPU nativa.

Reproducción desde la raíz con Node, Chromium, Playwright y una copia local de Three.js r128:

```sh
node --test --test-isolation=none tests/*/*.test.mjs
export THREE_R128_PATH=/ruta/three.min.js
python tools/gameplay-v2/smoke.py
python tools/presentation/smoke.py
ARPG_PREVIOUS_ROOT=/ruta/checkout-pr17 python tools/presentation/review-smoke.py
```
