# GODOT-011A — Refugio inicial y comparación de equipo

Integración de 010A (4568a810) y el trabajo de B 010B (5656f59e, PR #52). Entrega jugable de Edran, no modifica el juego web ni los núcleos de Loot/Balance 2.0.

## Recorrido
- El proyecto abre `scenes/refuge_start.tscn` en modo calibrado. Refugio de piedra y caminos, seguro, con minimapa, puertas, taller y Cubo. E interactúa cerca de cada servicio. El campo de entrenamiento está al sur. **H** permite volver desde la arena (confirmación si quedan enemigos/botín).
- Puertas de Cripta (1), Ruinas (10), Cavernas (20), con nivel y dificultad validados por los contratos existentes. El jugador conserva identidad, equipo, XP, inventario y autoridades al viajar. Las mazmorras siguen utilizando el generador semillado y validado, con enemigos, jefe, minimapa y salida desbloqueable. Al completar y usar E junto a la salida, se vuelve al Refugio si se partió de él.
- I muestra mochila en casillas con pictogramas originales por tipo, colores de rareza, equipo y detalle de pieza. Los cuatro indicadores de reemplazo (DPS básico, vida máxima, resistencia, armadura) muestran +++, --- o =, diferencia porcentual y valores anterior/nuevo. Comparación neutral, no estima rotaciones o efectos pasajeros. Usa las mismas fórmulas de estadísticas, gemas, estrellas, mejoras, sets y Cubo que el combate; no equipa, consume, guarda ni muta nada. Piezas no elegibles muestran motivo en lugar de números engañosos.
- T/C/P/N/M: estilos y distribución de 010B, con pestañas/fichas, confirmaciones, navegación y pausa de simulación. Escape cierra.

## Instalación
Desde play/godot usar Fetch/Pull en GitHub Desktop. F5 en el proyecto ya existente. El ensamblador de fuente también incluye nuevas rutas y dependencias por manifiesto. Mantener `arena.tscn` para pruebas históricas. No copiar scripts sueltos.

## Evidencia
Godot headless Linux con montaje completo y modelos: 28/28 refugio/comparación (incluye signos, intercambio inverso, nivel, preservación de autoridad, puertas, retorno, entrenamiento). 010B 157/157. 12 suites previas: 570/570 (incluye 010B y 24/24 combate/UI). Demo: 657/657 en siete suites. Pruebas automatizadas no sustituyen revisión visual/controles en PC del propietario.
`godot --headless --path <proyecto> --script res://tests/refuge_equipment_smoke.gd -- --no-save`

## Siguiente
GODOT-011B: generador y validador de regiones/entradas para 35 zonas peligrosas del catálogo de cinco actos; GODOT-012B: familias/encuentros. No son todavía zonas jugables de esta entrega. A integrará progresión geográfica y escenas después de revisar contratos. Arte del refugio provisional, sin pretender copiar interfaces ni escenarios externos.
