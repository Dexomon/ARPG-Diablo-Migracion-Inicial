# Auditoría Edran — 14/12/2026
## Evidencia y alcance
122A: 2443 archivos fuente, 673 scripts GDScript, 259 scripts de prueba, 32 módulos JavaScript .mjs. Distribución: 2348 archivos verificados, 78 suites, checkpoint 23/23 y menú 20/20. No equivale a auditoría línea por línea o certificación FPS. Gate inicial 123A: población 721/721, act progress 14/14, odds 497/497, builds 28 / 1344 comparaciones; loot histórico 34/38, publicación bloqueada. Fixture aislado en 124A.
## Sistemas
- Mundo: 35 regiones, cinco refugios y actos. Contextos se congelaban al desbloqueo; 123A ajusta exclusivamente regiones sin visitar. Visitas, bajas y fog persisten.
- Enemigos: siete arquetipos matemáticos, 22 familias regulares de catálogo y cinco identidades de jefe, ocho patrones. Grupos 6–15, activación hasta 32 por tanda a radio 68. Índice espacial exacto reduce búsquedas; no resuelve acumulación de nodos dormidos. Pool lógico/visual debe conservar bajas y salud.
- Balance: nivel 1–70; dificultad 0–23. Tormento T: HP=2.2*1.25^T, daño=1.5*1.18^T, XP=1.5+0.2T, oro=1.5+0.15T, iLvl máximo=70+3T. Meta 900 minutos no medida. XP cero si diferencia >=15. Oráculo nuevo compara directamente JS y GDScript 11760 perfiles + 47040 XP, 924 objetos, probabilidades, ataque/defensa y curvas; no certificar antes de gate.
- Loot: siete clases y slots, 17 bases (11 armas, seis armadura/joyería), 33 GLB de armas C. Cadencia normal 1/10, élite 1/2, jefe siempre; primera entrega de cada fuente garantizada. No alterar distribución/IDs sin versionado. Legendario lvl20, mítico lvl45, primordial lvl70 + T5 + fisura extrema 25. Economía runtime limita 0–3; 20 tormentos no activos económicamente. Requiere authority de unlock/highestRift y migración de guardado.
- NPC: 21 (9 técnicos, 12 narrativos candidatos), 20 facciones, 16 servicios históricos. Cinco puestos reales más cubo/alijo. B093 aporta 28 objetivos II–V aún no activos. Diálogo ambiental 124A no equivale a campaña.
- Guardado: dos slots semánticos, límite 16MB, 4096 recibos por ledger de recompensas/contratos; requiere volumen/segmentación sin truncar recibos.
- B/D: 190 y 796 rutas ausentes en raíces evaluadas, incluyen documentación, pruebas, assets y herencia, no número de features. 107 rutas exactas nuevas en 124A, siete coincidencias; C ya integrado.
## Prioridades
P0 gate, campaña con autoridad y persistencia, perfil FPS Windows, escalabilidad ledger. P1 Tormentos/economía, piedras/fisuras, pool actores/objetos, drops regionales. P2 renacer persistente, narrativa, variantes jefes/equipo, densidad y UI.
