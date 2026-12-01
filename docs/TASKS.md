# Backlog priorizado

El alcance de cada entrada delimita lo que se puede hacer cuando el propietario autoriza esa tarea. Las tareas propuestas esperan su autorización individual.

## ARPG-000 — Inicializar la documentación colaborativa

- **Descripción.** Inventariar el código y establecer instrucciones, entrega, decisiones y protocolo de pruebas compartidos.
- **Prioridad y estado.** P0, completada el 2026-12-01.
- **Dependencias.** Base local `main` en `78b5772` y alcance documental del propietario.
- **Alcance autorizado.** Las tres guías de agentes y los ocho archivos Markdown indicados en [HANDOFF](HANDOFF.md).
- **Riesgos.** Describir hipótesis como fallos reproducidos o confundir trabajo local con lo publicado.
- **Aceptación.** Documentación coherente, referencias al código y registro del estado real de Git, con el juego y el respaldo intactos.
- **Pruebas requeridas.** Estado y diff de Git antes y después, comprobación del contenido de los once Markdown y comparación de los ejecutables y el respaldo con la base.

## ARPG-001 — Establecer la línea base en navegador

- **Descripción.** Ejecutar [TESTING](TESTING.md) y registrar una referencia funcional de la base en 2D y 3D.
- **Prioridad y estado.** P0, en progreso. Fase A ejecutada en Cloud sobre `f534e8b`. El [informe](TEST_RESULTS.md) contiene los casos aprobados, los defectos reproducidos y las pruebas críticas pendientes para la continuación local.
- **Dependencias.** ARPG-000, navegador, servidor local y perfil descartable. Para 3D, acceso al CDN y WebGL.
- **Alcance previsto.** Ejecutar y documentar pruebas de la base. Los fallos se registran para una tarea propia.
- **Riesgos.** Crear un personaje puede reemplazar una partida local. La suite interna muta parte del estado y los drops dependen del azar.
- **Aceptación.** Cada caso del protocolo tiene resultado y entorno. Los bloqueos quedan acompañados de pasos de reproducción.
- **Pruebas requeridas.** Sintaxis, flujo de juego, consola y red, 2D/3D, pérdida o ausencia del CDN en una ejecución controlada y persistencia al recargar.

## ARPG-002 — Extraer una primera unidad de datos de balance

- **Descripción.** Mover un conjunto pequeño de tablas o fórmulas puras, preservando valores, nombres y orden.
- **Prioridad y estado.** P1, propuesta. Primera tarea de código recomendada.
- **Dependencias.** ARPG-001 con casos críticos reproducibles y fallos de base registrados.
- **Alcance previsto.** Solo la unidad elegida y el cableado indispensable de carga, manteniendo el script clásico y las funciones públicas existentes.
- **Riesgos.** Algunas tablas se amplían durante el arranque. Un cambio de orden puede alterar dificultad, drops o dependencias globales.
- **Aceptación.** Igualdad de datos y fórmulas, orden de arranque y comportamiento de los consumidores preservados.
- **Pruebas requeridas.** Comparación de datos o fórmulas seleccionados, sintaxis y regresión de arranque y de los consumidores afectados contra ARPG-001.

## ARPG-003 — Encapsular el guardado versionado

- **Descripción.** Delimitar la serialización y normalización del guardado y los datos que pasan desde el DOM.
- **Prioridad y estado.** P1, propuesta.
- **Dependencias.** ARPG-001 y revisión de los resultados de ARPG-002.
- **Alcance previsto.** Capa de persistencia y sus puntos de enlace. Se conservan claves, versión, formatos compatibles y momento de guardado.
- **Riesgos.** Pérdida de datos, conversión incompleta de `Set` y cambios accidentales del guardado disparado por interfaz o `pagehide`.
- **Aceptación.** La versión actual y una muestra compatible anterior cargan en un perfil descartable, y el respaldo se conserva donde corresponde.
- **Pruebas requeridas.** Sintaxis, inicio limpio, recarga tras progreso y equipamiento, restauración de pasivas y prueba de guardado anterior con copia descartable.
