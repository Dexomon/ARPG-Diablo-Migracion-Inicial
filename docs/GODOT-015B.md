# GODOT-015B — Campaña: inventario y núcleo candidato
Base exacta 014B f8180abaeac9d5911e7af7307e8c753bd55a6cab. Rama feat/godot-015b-campaign-content.

## Fuente y estatus (no confundir equivalencias)
- Biblia v0.8 docs/world/README.md, 01H-campana.md (temprana), 02-campana-y-guerra.md (revisión prevalente), catalogos/01-historia-y-campana.md, 02-personajes.md: dirección H aprobada, año 0 hallazgo y 700 expedición, libro, engaño en la torre, cinco dioses, restituciones, guerra, final abierto. Los nombres de personas/lugares y seis actos narrativos son propuestas; no fijar nuevos hechos.
- Prólogo (expedición), I Camino al archivo, II Los testigos del rey, III La torre bajo el mar, IV La guerra de los acuerdos, V Las cuatro restituciones, VI Nadie es dueño del mundo: seis actos **candidatos** de WORLD-002, no corresponden uno a uno con las cinco regiones técnicas. Falta puerto, capital, torre, santuarios y registros narrativos runtime: no asignarles IDs f#/l# ni representar liberación de Sárevan como encuentro de guarida.
- js/main.js ACTS, CAMP, INTRO/OUTRO, cpN/cpEv/talk: 5 actos técnicos de siete pasos; talk tablon, zona f#, 40+10*a bajas de campo, 15 cueva, 3 élites, boss guarida, regreso. Se conservan conteos y IDs, no los premios legacy. Textos originales nuevos de encargado (sin afirmaciones narrativas). La secuencia entre actos es experimental; legacy permitía seleccionar acto. tablon está en i2 según INT, no afirmar NPC separado con ID capitán.
- WorldCatalog: town, i0..i3 y f/c/l0..4 reales; fase inicial piloto de seis objetivos (Refugio, cuatro visitas a interiores, interact mapa). TUT/INT son antecedente, no exigir clase específica. QuestCore es piloto aparte y conserva sus IDs/recompensas. EncounterCore permite verificar cinco jefes técnicos, no son BO del Veyr confirmados.
- NPCs legacy: herrero/armero i0; mercader/joyero i1; tablon/cocinero/posadero i2; mapa/sacerdote i3. NPC-001–008 expedición y NPC-020–023 Tharun sólo referencias candidatas, sin diálogo activo, sin asignar NPC-009–019. NPCM, SQ (ocho secundarias con honor/astucia), LORE (15 páginas) inventariados, no importar callbacks, rewards ni afirmar lore antiguo como canon; futuros encargos independientes.
- Objetivo técnico por acto: brief -> field -> field-defeats -> cave-defeats -> elites -> boss -> report. 41 objetivos totales; un recibo puede confirmar varias bajas válidas. Fuente por objetivo; documentación y contrato prueban autoridad externa, sin persistencia ni economía ni integración de diario/NPC.
## Pruebas
Godot 4.7.2 en copia temporal de godot-prototype:
```sh
godot --headless --path godot-prototype --script tests/campaign_core/campaign_smoke.gd
```
Verificación de 5 actos y 41 objetivos, IDs y NPC/zonas/jefes verdaderos, DAG, orden, avance parcial, recibos repetidos/conflictivos, actor inactivo, targets y tipos inválidos, copia, restore por replay, estado adulterado, límite y cierre. Programador A debe aportar ledger autorizado e integración UI. No modificación de WorldCatalog, QuestCore, EncounterCore, assets, escenas o perfil.
