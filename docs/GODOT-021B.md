# GODOT-021B — Bestiario y colecciones
Base 020B 4a80714417f45004c3eae35cd799009779eacfe5. Rama feat/godot-021b-bestiary-collections.
## Fuentes y estatus
- js/main.js NAMEV/NEWV, S.bst, kill/hurt (1470–1486) y goblinT (1586): legacy agrupa familias (cada 25 bajas +1% daño, cap 10%); GODOT-012B usa 79 variantes/5 jefes. Registro por variante, no bonus, no añadir duende a roster. ACH bst 26 tipos no es equivalente; achievement/roster nuevo candidato 79.
- S.vis (loadZone), CAMP/cpEv/talk (799–816), 40 zonas y cinco actos técnicos; registro informativo no altera World/Campaign. Lore de biblia v0.8: canon y propuestas prevalecen sobre contradicciones históricas.
- LORE/loreDrop (1830–1831) 15 páginas, títulos exactos e índices, antes drop RNG y bonus cada 5; se conserva sólo título y fuente, texto histórico no adoptado, no RNG, premio ni drop. Códice incluye pasiva de clase/títulos/libro/bestiario; no migrar UI.
- TIT/tiS/renderCod (1834+): nov, elite, jefes, fis (sólo normal piloto), lore, mat reproducen umbrales verificables para estos dominios. pil, inm, leg, aca, par, gem, sea, hon, ast, pes, rb1/rb5/rb10 pendientes de autoridades de pilones, muerte, progreso, equipo/gemas, endgame, secundarias, pesca, renacer. No recalcular atributos/títulos equipados. ACH incorpora kills, élites, jefes, páginas, campaña y registro candidato; demás remitidos a ENDGAME_API y sistemas propietarios. Nada concede atributos/recompensas, ni se duplican claims.
- 153 entradas (79 bestiario,40 zonas,5 actos,15 páginas,6 títulos,8 hitos). State pule ledger de ocurrencias únicas, copias, caps y replay. A verifica que baja/visita/cierre/drop de página real existe y no se reutiliza el mismo hecho con otro ID, conserva fuente al restaurar; no importar S.bst automáticamente.

## Pruebas reales
```sh
node godot-prototype/tests/collection_core/source_oracle.mjs
godot --headless --path godot-prototype --script tests/collection_core/collection_smoke.gd
```
Godot 4.7.2 Linux en copia temporal, Node 24.22.3; todas las entradas, colección legítima completa, copias, rechazo faltas de evidencia/actor/tipos/perfil, IDs de evento/ocurrencia, restore y límites. A integra UI y persistencia; sin escena ni recompensas.
Resultado final: 653/653 checks, 15 títulos de página y 6 IDs TIT cotejados; colección de 153/153 completada por recibos simulados legítimos.
