# Arquitectura actual

## Estructura y carga

| Ruta | Responsabilidad actual |
|---|---|
| [index.html](../index.html) | Punto de entrada. Contiene el Canvas `cv`, controles y contenedores de interfaz con IDs que consume el código y manejadores `onclick`. Carga CSS y los scripts clásicos. |
| [css/main.css](../css/main.css) | Estilos base, temas claro y oscuro, paneles y navegación. Parte del estilo se define en HTML o en el marcado generado por JavaScript. |
| [js/boot.js](../js/boot.js) | Inicializa `window.__ready`, marca un arranque en curso con `arpg-boot` e instala la pantalla de error. Un arranque anterior marcado activa `arpg-no3d`. |
| [js/main.js](../js/main.js) | Datos, estado, combate, mundo, controles, renderizado, interfaz, persistencia y pruebas internas. |
| `docs/` y guías de la raíz | Documentación de migración, diseño, operación y coordinación. |
| `legacy/` | Respaldo excluido del desarrollo ordinario. |

El navegador evalúa `boot.js` al comienzo de `body` y `main.js` al final. Durante la evaluación, `main.js` crea interfaz y registra eventos. Cerca de la línea 191 hay un `render()` temprano, previo a varias extensiones de interfaz y persistencia. La línea 2220 ejecuta `load()`, `newc()`, `applyBar()`, `render()`, `startWorld('town')` y `menu('main')`. Luego elimina el marcador de arranque y establece `window.__ready = 1`.

El proyecto usa APIs del navegador. Canvas 2D sostiene la vista isométrica, el HUD y el modo de respaldo. El script carga Three.js r128 de cdnjs de forma dinámica cuando el modo seguro no está activo. El callback de carga ejecuta `init3()` y `rebuild3()`. Three.js aporta cámara ortográfica, escena y modelos procedurales en un Canvas WebGL bajo el Canvas 2D. El 2D sirve de respaldo ante falta de renderer o pérdida del contexto WebGL. Audio usa Web Audio y los controles incluyen teclado, puntero y Gamepad API. En el repositorio no hay manifiesto de paquetes, compilación ni backend.

## Sistemas, estado y contratos

Las referencias corresponden a `main.js` en la base `78b5772`.

| Sistema | Funciones, estado y dependencias |
|---|---|
| Personaje y objetos | `CFG`, `S`, `TREE`, `PARA`, `gen()` y `calc()` (líneas 2–147). `S` reúne equipo, inventario y progreso. La generación consume balance y dificultad, y `calc()` combina atributos, pasivas y equipo. |
| Simulación | `C`, `E`, `K`, `SK`, `PJ`, `loop()`, `step()` y `kill()` (líneas 192–261 y extensiones). `C` es la sesión activa, `E` son enemigos, `K` son entradas y `PJ` son proyectiles. El loop integra simulación, actualización de controles HTML y dibujo. |
| Mundo, misiones y recompensas | `Q`, `runQ()`, `loadZone()`, `startWorld()`, `ZID`, `OB`, `DR` y `NP` (líneas 264–308 y 499–591). `Q` aporta `spawn`, `tick`, `kill`, `end` y `hud`. Cambiar zona reemplaza colecciones de entidades; las bajas modifican `S` y pueden avanzar la actividad mediante `Q.kill()`. |
| Interfaz y entrada | `render()`, `menu()`, `ACT`, `applyBar()`, `OPT` y `KB`. Hay `onclick` en HTML y plantillas, delegación por `data-a`, handlers dinámicos y lectura de controles como `dif` e `ilvl` desde reglas de juego. |
| Presentación | `cv`, `cx`, `R3`, `SC`, `CAM`, `draw()`, `sync3()` y `rebuild3()` (líneas 660–742). WebGL consume entidades y posiciones de la simulación. El modo híbrido llama el dibujo 2D con sustituciones temporales de funciones y bioma. |
| Persistencia | `save()`, `load()`, `KEY = 'arpg-fase5'` y `SAVE_V = 13` (líneas 343–348 y 951–955). Serializa `S`, `Set` y valores de controles. Restaura el árbol como `Set`, normaliza algunos campos y respalda formatos anteriores en `arpg-fase5_bak`. Guarda desde `render()` y `pagehide`. Las opciones usan `arpg-opt`. |
| Diagnóstico | `ERR`, `TESTS` y `runTests()` (líneas 938–981 y extensiones). Las pruebas están integradas en el menú y pueden modificar estado; el protocolo prevé ejecutarlas con una partida descartable. |

Los identificadores de nivel superior comparten el ámbito de script clásico, aunque los declarados con `let` o `const` no sean propiedades de `window`. Las declaraciones duplicadas de `save()`, `load()`, `cast()` y `mkT()` conviven con extensiones que capturan y reasignan funciones como `calc`, `kill` y `loadZone`. Para identificar la ejecución efectiva hay que seguir tanto las declaraciones como las reasignaciones.

## Riesgos y secuencia propuesta

1. **Establecer una línea base** de arranque, 2D/3D, combate, transición y guardado con [TESTING](TESTING.md). Investigar con partidas descartables la inicialización temprana y la restauración si falla el CDN, WebGL o el acceso a almacenamiento. Son riesgos de revisión estática, con reproducción pendiente.
2. **Extraer un grupo pequeño de tablas o fórmulas puras**. Separar las que no necesitan DOM ni estado mutable de tablas que sí se amplían o reconfiguran en ejecución, como `CFG` y `SK`. Preservar orden, nombres y valores durante la transición.
3. **Aislar la persistencia y la entrada a la interfaz** tras comprobar el formato de partidas y los manejadores clásicos. Hacer explícitos los datos que entran desde el DOM, conservar el guardado en los puntos actuales y conservar temporalmente los nombres globales que todavía use el HTML.
4. **Separar sistemas completos de forma incremental**. Usar el contrato `Q` para delimitar actividades y combate, y explicitar qué datos consume cada renderer. Validar por extracción. Considerar módulos ES cuando el arranque, las dependencias y las referencias globales tengan un contrato explícito.

El [plan de migración](MIGRATION_PLAN.md) documenta la estrategia histórica. Las etapas anteriores son trabajo propuesto y se autorizan individualmente en [TASKS](TASKS.md).
