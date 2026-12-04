# GODOT-027B — Encounter telegraph view
Base #78 4feaf1fcf87df61b038f1695ddff4bae75adefcf.
Presentación Node3D real de 022B: recibe warning/action/phase/cancel de los
cinco jefes, figuras XZ low poly, círculos/discos/abanicos de líneas/conos,
anillos de fase y runas de invocación. Reloj inyectado y dedup; consume sólo
evento recibido, no programa ataques. Máx. tres mallas efímeras. clear tras
muerte/remoción. Forma, alpha, colores, duraciones de flash y medidas en
metros son adaptación artística original. Las duraciones de aviso, count
y fases verifican BOSS_MECHANICS_API (fuente bossTick legacy y propuestas
explicitadas en GODOT-022B); no asumir equivalencia de radios/unidades.
A debe pasar colocación real, anclar geometría, validar intención y ejecutar
mecánicas una sola vez; no usar preview como hitbox. No nuevos enemigos/daño.

## Pruebas
Godot 4.7.2 headless `godot --headless --path godot-prototype --script tests/boss_view/telegraph_smoke.gd`:
12684/12684; cinco jefes desde State.advance real, progresión, pausa/replay,
acción sólo explícita, cancelación de invocación, fases, muerte, cotas,
colocación congelada y límites, mallas con AABB y limpieza. 4096 pares
warning/cancel, 8192 IDs sin desborde. La prueba adicional de vértices
usó inicialmente un método no disponible de ImmediateMesh; se quitó esa
consulta inválida y se verificó geometría real por AABB y surface_count,
sin modificar reglas para ocultar fallo. Sin certificación visual física.
Ver BOSS_VIEW_API.

## Regresión acumulada de la serie 024B–027B
Ejecutadas sobre el árbol de los cuatro PR en copia aislada importada:
- Vistas: world 85446, campaign 45, collection 443, boss 12684.
  Total 98618/98618.
- Núcleos: world presentation 1385, campaign 663, collection 653, boss
  1542, asset 2636, interior 2131. Total 9010/9010.
- Total Godot: 107628/107628; editor --import sin errores.
- Tres oráculos de fuente de world presentation, collection y boss, OK.
  `node --test tests/models-v2/*.test.mjs tests/gameplay-v2/*.test.mjs`
  30/30. No sustituye prueba de gameplay ni QA de pantalla.
