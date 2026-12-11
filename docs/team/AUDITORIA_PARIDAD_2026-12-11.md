# Auditoría de paridad navegador → Godot — A-20261211-031
Fecha: 11/12/2026. Fuente fija: A #310 09a6ec6f9b755464ba14a3e9149f19b6b78e37ee; distribución 092A e5303d6fd2c83bba213353caeced3e6e5c975f08. Inspección directa del árbol, js/main.js (2.259 líneas, blob e76871c836366856b1da3abcd14ac91c05e95deb), docs/GAME_DESIGN.md y consumidores GDScript. No ejecución nueva del navegador, no auditoría exhaustiva de todas las reasignaciones JS; números de líneas orientativos de esa fuente. No equivaler existencia de módulo a integración efectiva.
## Prioridades de paridad funcional
| Área | Evidencia legacy | Godot 092A observado | Trabajo / responsable |
|---|---|---|---|
| Clases | CFG.classes, applyBar (1418), POOL, runas | Arena SkillAuthority/SkillRuntime, siete clases; piloto V2 dos habilidades legacy | A integrar autoridad de clase y seis slots al mundo V2; D 097D HUD real, 098D contraste |
| Combate | hurt/ouch/cast, proyectiles | Player/Enemy/CombatBridge, iconos afijos, HUD guardián; piloto V2 real | A reforzar integración; D 096D/098D QA de legibilidad |
| Densidad | genEvents 639, afeInit 1614, miniBoss 1853 | V1 packs, invocaciones, refuerzos; V2 packs canónicos 6–15, sin todos los sistemas V1 | B 083B–088B, 109B–111B; A incorporar sin duplicar población |
| Mundo | loadZone 522, travel 556, snapZ 1326 | V1 transiciones; V2 35 regiones seleccionables y piloto de combate, sin viaje en 092A | A 093A/094A hubs/contacto, B 107B–109B, D 091D–095D |
| Exploración | puertas, POI, waypoints, fog, eventos | V1 region_minimap y tránsito; piloto V2 marcadores sin descubrimiento persistente | A mapa y navegación V2; B 110B–112B, D 093D/099D |
| Mazmorras | cuevas, minas, criptas, rutas secretas (1890) | DungeonBridge/DungeonView, layouts v1; variantes V2 B #307/#311 aún aisladas | A integrar entradas y retorno; B 089B–092B, 112B; D 100D–102D |
| Botín/equipo | gen/lootX/equip, sets y poderes | LootBridge/RewardIssuer, inventario, workshop y alijo, no recompensa en piloto V2 | A única autoridad de recompensa y perfil; D 109D, validar paridad por recibo |
| Comercio | shopP 560, cube 886, renderJoy 1531 | workshop_authority, CubePanel, StashPanel, servicios en V1 | A pruebas de compra/venta/taller V2 tras hubs; D 083D/084D/109D |
| Dificultad | DIFS 46: 4 base + 20 Tormentos | Arena DIFFICULTIES enum 4; V2 adapter acepta 0..3 | B 097B/124B; A extender de forma explícita con Balance real, no truncar ni inventar |
| Nivel/Paragon | para 142, nivel 70 | Arena Paragon, Progression y perfil | A mantener reglas 2.0; pruebas de curva 12–18 h requieren playtest, no estimar por líneas |
| Campaña | bounty 277, actBoss 290, objetivos y decisiones | CampaignSession/Journal, quest core; 28 encargos y variantes candidatos | B 093B/110B/115B/116B; A validar continuidad y desbloqueos |
| Aventura | bounty y contratos | ActivityCatalog/board candidatos; no consumidor RiftRun en Arena observado | B 117B/121B, D 104D; A integrar expedición y recibos |
| Fisuras | riftQ 293, grGo 308, guardianes, piedras | RiftRun (MAX_ALIVE 64, progressUnits 1000, guardian gate, timeout), aislado respecto de Arena observada | B 118B–121B; D 105D; A reloj propio, aparición, resultado y recompensa única |
| Gemas legendarias | lgGrant 1775, rangos | GemBridge y núcleo de gemas; el loop de fisura no está unido en Arena | A verificar upgrade/receipts con core y recompensas; no importar fórmulas legacy incompatibles |
| Temporada/logros | SEAS/SPT/SR 1893–1897, seaAdd, ACH | EndgameCatalog y EndgameState con pruebas/recibos; no import visible en Arena | B 122B, D 107D; A conectar eventos comprobados y reclamación |
| Renacer | rbAsk 2039, ajustes v43 2195–96 | RebirthRules quote, cap 20, Paragon 100+25*n; no import visible en Arena | B 123B, D 108D; A transacción atómica, mantener fórmula aprobada |
| Secretos | salas secretas 1890, startGoblin 2221 | B secret_routes y dungeon_secret_routes candidatos | B 112B–113B, D 102D–103D; A acceso por evidencia y salida |
| Contenido extra | mascotas/compañeros 630, islas/barco 2156–2203 | No paridad de experiencia demostrada por inspección | B 114B diseño aislado de archipiélago; A backlog posterior mascotas/compañeros, movilidad y navegación |
| Presentación | canvas/Three.js, paneles legacy | modelos, menú, HUD, recursos D; World V2 visual aún básico | D 090D–113D, A import selectivo; GPU Windows y FPS pendientes |
## Referencias externas e implicaciones (no copiar arte ni reglas)
- Diablo III: [Adventure Mode 2.3.0](https://news.blizzard.com/en-gb/article/19842936/patch-2-3-0-preview-adventure-mode), [Greater Rifts 2.1.0](https://news.blizzard.com/en-us/article/15487814/patch-2-1-0-now-live). Adoptar separación campaña/aventura y bucle de objetivos → expediciones → mejora; conservar diseño Edran.
- Last Epoch: [Monolith of Fate](https://support.lastepoch.com/hc/en-us/articles/46361839099931-What-is-the-Monolith-of-Fate), [Monolith Overhaul](https://forum.lastepoch.com/t/monolith-overhaul/37245). Inspiración: rutas con decisiones, riesgo y dificultad escalable; no reemplazar curva 2.0.
- Grim Dawn: [Devotion](https://www.grimdawn.com/guide/character/devotion/), [Shattered Realm](https://www.grimdawn.com/guide/game-settings/shattered-realm/). Objetivos de exploración con progreso vinculado al personaje, expediciones con avance; diseñar rutas originales.
- Path of Exile 2: [Atlas/endgame, referencia comunitaria](https://www.poe-vault.com/poe2/guides/atlas-guide). Inspiración general: mapas conectados y elección de contenido, no asumir equivalencia a versión actual ni implementar sistema monetizado.
## Secuencia A propuesta (ajustable por gate)
093A hubs físicos; 094A tránsito piloto con contacto; 095A mapa y descubrimiento V2; 096A conservación de estado de encuentros al revisitar; 097A evento regional (fuente única); 098A entradas de mazmorra; 099A contrato de actividad real; 100A fisura piloto con reloj/resultado; 101A recompensa y perfil transaccional; 102A seis habilidades en expedición real; 103A campaña V2 opt-in; 104A extensión de dificultad canónica; 105A endgame y renacer; 106A regresiones y promoción. Orden ajustable, no autoriza publicar sin gate.
48 bloques adicionales B/D, A-031: 107B–130B y 090D–113D. Prioridad a consumidores reales, no otra implementación paralela. Mantener colas previas, SHA exacto por rol, pruebas efectivas, no C.
