# Estado del proyecto

## ARPG-ROADMAP · Dirección propuesta

ARPG-001 sigue en progreso tras A2 y ARPG-002 espera el cierre de la línea base crítica. El plan estratégico incorpora Balance 2.0, UI 2.0, Combate 2.0 e identidad propia mediante entregas reversibles. La nueva evidencia es de inspección y cálculo de fórmulas. Las mediciones de memoria gráfica, ritmo y utilidad marginal quedan pendientes. [Auditoría técnica](TECHNICAL_AUDIT.md) · [Hoja de ruta](MASTER_ROADMAP.md)

## ARPG-001 · Estado tras Fase A2

En Cloud, un Cazador completó un contrato en 2D y conservó el oro, el botín y la XP tras recargar. La fisura natural llegó al Guardián; la victoria y sus premios se comprobaron en un recorrido asistido. Quedó establecida la referencia de los diez umbrales y del primer premio de temporada. Fase B sigue abierta para la comparación del renderizado y los controles con GPU física. [Evidencia de A2](TEST_RESULTS.md#fase-a2--contratos-fisuras-y-temporadas-2026-12-01-utc)

## ARPG-001 · Fase A en progreso (2026-12-01 UTC)

La base publicada en `f534e8b` arranca en Cloud con Canvas 2D y con WebGL por software cuando recibe Three.js r128. Se verificaron personajes, controles, transiciones, combate, equipo, progresión y recarga. La suite dio 33 de 33 en cada modo, con un defecto de presentación. Quedan la carga directa del CDN en navegador, la comparación gráfica en equipo físico y el cierre de actividades con recompensa. El alcance por caso y las condiciones de prueba están en [TEST_RESULTS](TEST_RESULTS.md).

## Estado histórico al cierre de ARPG-000

ARPG-000 completó la documentación colaborativa sobre `main` en `78b5772`. La migración sigue en la etapa de extracción de archivos. La lógica activa continúa concentrada en `js/main.js`.

| Sistema identificado | Estado de implementación y verificación |
|---|---|
| Arranque e interfaz | Menús, creación de personaje, HUD, mapa, opciones y manejadores presentes en código. Flujo en navegador pendiente. |
| Combate y personaje | Clases, atributos, habilidades, progresión, élites y jefes presentes. Falta establecer resultados base en ejecución. |
| Mundo y endgame | Refugio, zonas, actividades, campaña y fisuras presentes. Transiciones y objetivos pendientes de prueba. |
| Objetos y persistencia | Botín, equipo, inventario, economía y guardado local versionado presentes. Falta comprobar guardado y carga con partidas descartables. |
| Renderizado | Canvas 2D y Three.js opcional presentes. Falta verificar ambos modos y el comportamiento con WebGL o CDN no disponibles. |

**Pruebas confirmadas.** El [registro de extracción](EXTRACTION_CHECKS.json) conserva resultados históricos de sintaxis y referencias. ARPG-000 hizo inspección estática, verificó el alcance documental con Git y comprobó la preservación de los archivos del juego. No se corrió la suite interna ni se validó juego en navegador.

**Problemas identificados en código.** El orden de reasignación de funciones es parte de la ejecución efectiva. Los manejadores HTML dependen de globales. `render()` dispara el guardado y consume valores del DOM. La traducción disponible es parcial, según la sección v13 de `main.js`.

**Riesgos pendientes de investigar.** Retrocompatibilidad real del guardado, arranque en modo seguro, comportamiento ante errores de CDN o WebGL y efectos de la reconstrucción de zonas sobre el renderizado. Ninguno se registró como fallo reproducido durante ARPG-000.

**Próxima tarea.** ARPG-001 establece la línea base con [TESTING](TESTING.md). ARPG-002 es la primera extracción de código propuesta después de esa validación. El detalle del análisis está en [ARCHITECTURE](ARCHITECTURE.md) y el estado de la entrega en [HANDOFF](HANDOFF.md).

## Base inspeccionada
- Prototipo original: `ARPG – Fase 1 (1).html`
- Tamaño observado: aproximadamente 402 KB; 2.294 líneas.
- Contiene HTML, CSS y dos bloques JavaScript inline.
- La interfaz usa atributos inline como `onclick` y el código depende de funciones/variables globales. Por eso el script principal se conserva como script clásico.
- El juego combina Canvas y Three.js/renderizado 3D; no se cambia el motor en esta etapa.
- Se observan guardados en `localStorage`, pero el usuario decidió iniciar partida nueva.

## Objetivo visual
Dirección artística inspirada en Diablo IV, sin copiar sus recursos: fantasía oscura, contraste alto, paleta de carbón/piedra, metales envejecidos, acentos rojo sangre y ámbar, tipografía sobria, paneles ornamentales discretos, atmósfera lúgubre y efectos legibles.

## Etapa al terminar la extracción
Extracción mecánica de estilos y scripts a archivos separados. Pendiente de prueba manual en navegador. No se considera validada hasta abrir el proyecto y revisar menú, creación de personaje, mundo, combate, inventario, mapa y consola.
