# GODOT-132A — mayor densidad regional

Solicitud de playtest 17/12: grupos más grandes y frecuentes tanto en campaña como Expediciones. Aumento aditivo y determinista; no se alteran posiciones, IDs, eventos, arquetipos ni orden de los miembros previos. Los nuevos enemigos son regulares; no se multiplican jefes, élites ni eventos forzados. No se cambian límites de activación física ni reglas de recompensas. En una región ya visitada las nuevas IDs son enemigos nuevos, no resurrecciones de IDs derrotadas.

## Pruebas locales reales
Godot 4.8 headless, proyecto mínimo con dependencias del commit 131A y los cambios de 132A.
- Campaña: 210/210 mapas (35 regiones × 3 semillas × 2 dificultades), 0 fallos. Miembros 148323 → 221176 (+49,1%); grupos roaming regulares 11869 → 14711 (+23,9%); incremento mínimo 42,0% miembros y 19,6% grupos. Test valida igualdad del prefijo anterior, IDs, terreno, especies, eventos, determinismo, topes de grupo y población.
- Expediciones: 210/210 mapas, 267700/267700 comprobaciones. Miembros 149948 → 234236 (+56,2%); grupos 14356 → 18023 (+25,5%). Crecimiento mínimo 46,1% miembros y 25% grupos. Identidades y terreno anteriores preservados; 35 proyecciones reales del adaptador.
- Pendiente gate integral Godot y medición de FPS en hardware de Dexo. La densidad lógica no equivale a actores visibles simultáneamente.
