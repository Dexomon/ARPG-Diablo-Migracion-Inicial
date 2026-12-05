# GODOT-009B — Núcleo local de endgame
Base 017B 3e9f028a4e347ca27faecfb23a2a1290abfcdee6. Rama feat/godot-009b-endgame-core.

## Inventario
- js/main.js SEAS/SPT/seaS/seaTier/seaAdd/seaClaim/seaMax (1893–1905): períodos mensuales UTC, 12 nombres, 10 umbrales 50/120/220/350/520/740/1000/1350/1750/2250, historia 6 marcas, puntos por bajas, élite, mini, jefe, fisura normal/extrema, pilones. SR/TIT daban recompensas y título; NO migrados. Centésimas exactas, misma fórmula para actividades compatibles, pilones no implementados. No prometer servidor, ranking multijugador, reinicio automático, reloj real, títulos ni caducidad del progreso.
- ACH/achTick (889,1509,1844,2007,2033,2042,2191,2237): logros vitalicios y pago automático. 21 objetivos comprobables de bajas, élites, jefes, nivel, campaña, rifts y GR. Legacy grMax era siguiente tier; usar tier completado verificado, GR minLevel 70 según Activity. Legacy rift counter era agregado; r10/r50 se limitan provisionalmente a normal para no inferir semántica faltante. No reemitir premios vitalicios cada mes: A verifica historia externa.
- Restantes ACH: Paragon (par/par100/par500), die, gem/gem8, i100/i1k, pet/comp/skin/bst/bp/wp/t100/hc30/ks, p10/p50/lo5/lo15/lg1/lg50/lg100/bs500, pez10/pez50/pez6, pet2/pet4, rb1/rb5/rb20, isla1/isla6, gr1/gr20 (reino de duendes, no GR), pendientes por autoridad/catálogos específicos; no inventar eventos, contadores ni recompensas. No hay sistema separado de capítulos en legacy localizado: CAMP de siete pasos × cinco actos, hitos camp1/camp3/camp5. Mantener capítulos como lectura de esos hitos técnicos, no historia definitiva, no gate de mundo.
- QT/offerQ/qk/claimQ, bounty/openCache, riftQ/grGo: contratos y campamentos separados, piedra consumida externa, guardián, 900s extrema. ACTIVITY_API conserva entry_quote, resultados y autoridad de recompensas. QuestCore conserva prerequisitos, claims y objetivos piloto. contract-1/quest-1 son objetivos experimentales de cierre, no modifican reglas de acceso, no sustituyen autoridades. Campaña 015B y World f0..f4 dan contexto de los 5 actos técnicos.
- Diferencia explícita: el núcleo registra intenciones y estadísticas dentro del período; estado no es saldo de recompensas. Pruebas con ledger simulado por test, sin juego ni online. A integra reloj/almacenamiento externo de recibos, eventos de combate/actividades/quest, reconciliación de claims y fuente de verdad del nivel y logros vitalicios.

## Reproducción
```sh
godot --headless --path godot-prototype --script tests/endgame_core/endgame_smoke.gd
```
Godot 4.7.2 en copia temporal. Valida 33 objetivos, saturación y umbrales, ID y período estrictos, recibos repetidos/conflictivos, reloj cerrado/retroceso, personaje activo, nivel y actividades auténticos, quotes obsoletas/adulteradas/duplicadas, copia, restore y límites. No se otorga recompensa ni se modifica gameplay, UI o guardado.

Prueba final de la cadena acumulada en la misma copia temporal importada:
- asset_smoke.gd: 2636/2636.
- campaign_smoke.gd: 663/663.
- interior_smoke.gd: 2131/2131.
- endgame_smoke.gd: 372/372.
- node godot-prototype/tools/asset_core/export.mjs --check: 22/22 modelos.
- node --test tests/models-v2/*.test.mjs tests/gameplay-v2/*.test.mjs: 30/30 tests, 0 fallos.

Total 5802 comprobaciones Godot; no se ejecutaron escenas de gameplay ni release.
