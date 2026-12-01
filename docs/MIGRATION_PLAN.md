# Plan de migración progresiva

## Etapa 0 – Respaldo y extracción (realizada en este paquete)
Separar CSS y JavaScript del HTML sin reescribir la lógica. Mantener copia original.

## Etapa 1 – Validación funcional
Abrir con servidor local y comprobar: menú principal, nueva partida, selección de clase, carga del mundo, movimiento, combate, habilidades, botín, inventario/equipo, misiones, fisuras, mapa, opciones y pruebas internas. Revisar consola y errores de red.

## Etapa 2 – Estabilizar puntos de entrada
Documentar dependencias, variables globales, orden de inicialización y subsistemas. Mantener un único punto de arranque.

## Etapa 3 – Extraer datos de configuración
Mover tablas puras de balance y contenido a `js/data/` (clases, objetos, rarezas, enemigos, habilidades, mundo). No mover funciones junto con los datos si tienen dependencias de runtime.

## Etapa 4 – Extraer sistemas, uno por vez
Orden propuesto tras mapear dependencias: `core/`, `player/`, `items/`, `combat/`, `world/`, `ui/`, `render/`. Cada extracción debe terminar con una prueba de regresión antes de seguir.

## Etapa 5 – Dirección visual
Crear tokens CSS y capas de estilos por interfaz. Rediseñar primero menú/HUD/paneles, después inventario y árbol de habilidades, y finalmente efectos/escenarios. No reemplazar el renderizador ni los modelos hasta definir un plan de assets y rendimiento.

## Reglas de seguridad
- No editar el archivo de `legacy/`.
- Hacer un commit antes y después de cada extracción.
- No permitir que Claude y Gemini editen simultáneamente el mismo archivo/working tree.
- El agente que no programa en ese turno revisa el diff y reporta fallos; el agente que programa integra los cambios.
- No aceptar una migración grande sin pruebas funcionales.
