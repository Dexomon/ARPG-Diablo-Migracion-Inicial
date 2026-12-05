# GODOT-032C · Auditoría independiente

Base fuente #81 016f83c9a90836970f5e8d0cbf23259c6376eceb; pila con vistas hasta #88 3487cae954de9af6e5622ddb2010bff3cd160859. Distribución inspeccionada play/godot fdc9ceac24fc4f3b22df0e37f9b2e23bcc99bb1b. El manifiesto identifica el mismo gameplay de #81: 614 archivos declarados, 614 SHA-256 coincidentes. Las tres vistas nuevas sólo se instanciaron en pruebas independientes.

## Matriz de migración

| Sistema y fuente original | Estado en el corte auditado | Evidencia y límite |
|---|---|---|
| Inicio/escenas y gameplay web (js/gameplay-v2/combat.mjs:5) | Jugable en Godot | scenes/start_menu.tscn:3 → scripts/ui/start_menu.gd:7 → scenes/refuge_start.tscn:3 → arena. Selección y persistencia bajo scripts/character/profile_store.gd:42. |
| Balance, objetos y taller (js/balance-v2/character.mjs:18, loot.mjs:80, gems.mjs:79, cube.mjs:133) | Núcleos montados en release y puente jugable | scripts/arena.gd:15–21, combat_bridge.gd:14 y resonance_bridge.gd:14–20. La última ruta se construye con nombres, una búsqueda exclusiva de preload omite sets/Cubo. |
| Habilidades (main.js:1418,1909), Atlas y Paragon | Jugable con adaptaciones | scripts/integration/skill_runtime.gd:69, scripts/arena.gd:24,110–115. El manifiesto expone 140/700 compatibles, además de adaptaciones de curación y explosión. Esta auditoría no combatió manualmente con cada combinación. |
| Región, Refugio y mazmorras | Jugable parcialmente | scripts/arena.gd:70–91,524; los catálogos de campaña, interiores o jefes que sólo tienen consumidores de prueba no certifican una actividad terminada en el mapa. |
| Alijo (main.js:841–842), presets | Núcleo y vista aislados | scripts/stash_core/stash_rules.gd:24, build_core/preset_rules.gd:56. El filtro de inventario tiene integración aparte. Falta transacción y persistencia de estas vistas. |
| Ofertas, fisura y temporada | Núcleo y pruebas; selector separado | scripts/activities/rift_run.gd:24, contracts/ENDGAME_API.md. La cotización no acredita una entrada pagada ni una recompensa final. |
| Renacer, pesca y sistemas complementarios (main.js:1998,2039) | Renacer sólo cotizado; no se identificó flujo de pesca desde las escenas | scripts/rebirth_core/rebirth_rules.gd:10. Balance 2.0 reserva decisiones sobre migración. |
| Legado HTML y módulos web | Referencias independientes | legacy/ARPG – Fase 1 (1).html, js/main.js:1241, js/{presentation,models-v2,passives-v2,game-v2}. No son dependencias del proyecto Godot. |

## Hallazgos y orden de acción

1. **Alta para integración del selector, C/A.** En scripts/stash_view/authority_panel.gd:110 submit compara todo el snapshot. En el proveedor de actividades cambia nowMs aunque revisión, piedras, perfil y oferta sigan vigentes. Reproducción en tests/migration_qa/clock_probe.gd: seleccionar Iniciar con nowMs=0 y confirmar con nowMs=16. Se observaron cero callbacks y «La vista cambió». Antes de integrar #88, comparar identidad, revisión y cotización vigente y volver a evaluar vencimiento contra el reloj nuevo. Mantener el rechazo ante cambio de saldo/estado, duplicado o timeout.
2. **Media para validación de release, A.** tests/resonance_gameplay_smoke.gd:24 abre el JSONL omitido expresamente por el manifiesto. Una distribución recién extraída sin generar el oráculo falla «canonical fixture coverage». El runner genera ese archivo únicamente en su copia temporal usando los oráculos publicados. Incorporar este paso al comando de QA de distribución.
3. **Cobertura de integración, A/B.** A debe ensayar escritura atómica, rollback tras error y recarga de alijo/presets antes de instalar atajos. B debe validar entradas y eventos de región con el adaptador de escena que monte A; sus entregas posteriores a #81 quedan fuera de este corte.
4. **Aceptación en hardware pendiente.** Layout y foco headless no miden contraste físico, rendimiento GPU, navegación con mando real ni Windows. El arranque y las pruebas se ejecutan en copias transitorias con datos XDG aislados.

## Grafo de dependencia

Se recorrieron escenas y scripts desde project.godot, además de otra pasada desde todos los tests. En la pila, 102 scripts se alcanzan desde proyecto/escenas y 42 sólo desde tests; en la distribución, 122 y 38 respectivamente. El inventario completo por ruta y la lista de aristas se regeneran con tools/migration_qa/audit.py. Los loaders opcionales de Balance/Loot y los modelos provienen del montaje. En la pila se identificaron 52 literales candidatos ausentes y en la distribución 14; incluyen nombres de archivos user:// construidos por pruebas y fixtures generados. No equivalen a 52/14 errores de importación. La ruta dinámica de los cuatro módulos de resonancias se resolvió desde su tabla real. Las vistas 029C/030C/031C tienen únicamente consumidores en pruebas. Un módulo de ayuda leído desde un test es distinto de un adaptador vivo de actor; las ramas demo/training se ensayan por separado.

## Resultados de ejecución

- Base #81 sola: 102 scripts con ruta desde el proyecto, 37 sólo desde pruebas. Los cinco scripts añadidos por las vistas aparecen exclusivamente en el segundo grupo.
- Release fijada: importación limpia y **69/69 scripts headless aprobados**, cero timeouts y cero diagnósticos ERROR en la corrida con los parámetros documentados. Ver [registro por script y flags](../tests/migration_qa/RESULTS.md).
- Pila de vistas: importación limpia, **4/4** scripts aprobados (alijo, presets, actividades y prueba adversarial). La sonda de reloj separada reprodujo el problema indicado arriba.
- Web: desde la raíz, node --test --test-isolation=none tests/*/*.test.mjs produjo **163/163** aprobadas, cero omitidas. Node no ejecuta aquí pruebas de navegador.
- Pruebas preliminares sin flags/oráculos mostraron rechazos de modo y fixtures ausentes; el editor emitió errores de socket con red local restringida. Se repitió en copias limpias con sockets disponibles, sin tocar las pruebas publicadas. El runner final registra salida y diagnósticos incluso si Godot devuelve código cero.
