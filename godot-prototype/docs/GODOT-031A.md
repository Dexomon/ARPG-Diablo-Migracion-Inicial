# GODOT-031A — Circuito piloto de campaña y servicios
Base exacta #91: 5c4c5bcd27b77d1339929879e93e0209cf44a3ff; distribución de referencia c579481832ebe0a1d5688c3324f591fe0a0440e2. Continuidad de A, no reiniciar 030A ni modificar rutas de B/C.

## Juego
- J abre el diario original 025B (41 objetivos técnicos, cinco actos); modal bajo el mismo controlador de pausa. Los objetivos se proyectan de CampaignProgress, no de botones. E cerca de una puerta de servicio en el Refugio entra a uno de cuatro interiores canónicos i0–i3; E en la salida vuelve a su puerta, conserva el jugador y el inventario.
- Geometría piloto desde InteriorGenerator/Validator: piso, perímetro cerrado, salida alcanzable, nueve NPC con marcador y decoración no bloqueante. No son los futuros kits modulares 033B. No se introducen servicios económicos ni buffs: sólo consultas descriptivas, con contacto y contexto/revisión propios.
- Secuencia real del Acto I: llegada, visitas i0/i1/i2/i3 en orden, consultar Guía de Caminos (mapa-routes), volver al Gremio y hablar con Capitán, entrar a Campos, derrotar 40 hostiles y 15 en Cueva. Recibos privados a partir de transición confirmada, contacto y baja registrada por autoridad de región; no se aceptan saltos ni duplicación. El diálogo se muestra en J. No premios nuevos, sólo loot/XP/ingresos ya existentes por baja.
- Bloqueo comprobado: 10/13 objetivos iniciales alcanzables. El objetivo 11 pide tres élites del Acto I, pero RegionCatalog.PROFILES[0] únicamente permite frágil/normal/resistente; tampoco hay élite en las guaridas del acto (sólo jefe añadido). No simular bajas ni convertir resistentes en élites. HUD avisa; desbloquear con revisión explícita de contenido y contratos, luego guarida y retorno con informe. No se certifica Acto I completo ni la campaña narrativa canónica.
- Campaña transitoria por sesión. F6 y transiciones conservan exactamente perfil v3, XP e inventario, no el diario. Esc advierte antes de volver al título. Se necesita migración versionada y ledger confiable para persistencia y recompensas. Sin modificación a Balance, Loot, pasivas, catálogos, archivos de B/C.

## QA
Linux Godot 4.7.2 headless, copia de release 030A + cambios de fuente, XDG temporal independiente, Balance/Loot y activos reales. Las pruebas inducen contacto con posiciones de fixture y muerte desde los actores reales (no una prueba manual de habilidad).
- tests/campaign_gameplay/test.gd -- --calibrated --no-save: 56/56.
- tests/campaign_gameplay/save_smoke.gd -- --calibrated --isolated-campaign-save: 9/9, requiere XDG_DATA_HOME nuevo con basename edran-campaign-save-*. Guardado real, checkpoint anterior byte a byte, recarga XP y reset previsto de diario.
- Campaign core 663/663, Interior core 2131/2131, Campaign view 45/45.
- Refuge equipment 28/28, Region gameplay 45/45, World tour 159/159, Discovery gameplay 68/68, Secondary menus 157/157, Start menu save 9/9.
- Resonance gameplay 46/46 tras generar el fixture que play/godot omite. Desde una copia separada del repositorio con fuentes:
  git worktree add --detach ../edran-core-qa fe413008f29d69f64fd4de74dca5d09ed27146ec
  node ../edran-core-qa/godot-prototype/tests/loot/resonance_oracle.mjs > <copia-QA-de-play>/tests/loot/resonance_oracle.jsonl
  godot --headless --path <copia-QA-de-play> -s tests/resonance_gameplay_smoke.gd -- --require-resonance --calibrated --no-save
  (958 filas de oráculo; no incluir el JSONL generado en la distribución). No se modificó la prueba para hacerla pasar.
- Escena/importación Linux, sin prueba visual en Windows/GPU, mando físico ni medición de FPS.

## Próxima integración
Resolver incompatibilidad élite de Acto I con B preservando layout v1; sustituir visual de interior con futuro kit 033B revisado; persistencia con migración, Códice; C 033C/034C previas y paneles, transacción real de alijo/presets/actividades. No tocar tareas de terceros en progreso.
