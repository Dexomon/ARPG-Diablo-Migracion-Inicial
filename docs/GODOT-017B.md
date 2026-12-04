# GODOT-017B — Interiores y servicios
Base 015B 9a965944510dd8fd6c65bf1f584c578d82716398; rama feat/godot-017b-interiors-services.

## Inventario y límites
WorldCatalog define exactamente cuatro zonas seguras con retorno único a town.
| Zona | Servicio World | NPCs reales INT/NPCM | Props de fuente efectiva |
|---|---|---|---|
| i0 Herrería | blacksmith | herrero, armero | forge, anvil, rack, barrel, table, crate |
| i1 Tienda del Mercader | merchant | mercader, joyero | shelf, counter, crate, barrel, rug, lamp |
| i2 Gremio de Aventureros | guild | tablon, cocinero, posadero | table, bench, fire, board, shelf, rug, barrel, banner, lamp |
| i3 Templo de la Aurora | temple | mapa, sacerdote | altar, candle, bench, pillar, rug, lamp, banner |

Fuente js/main.js INT inicial (1547–1550), ampliaciones 1690–1691, 1884, 1937–1938, FOOD 2015 y MAEI 2243. ZR.c final spider/bat/slime/skeleton/scorp/ghoul; ZR.h ghost/skeleton/imp/goblin/wraith/cultist, pertenecen a c/m y h/s hostiles (533–540, 1368), no importarlos a i0..i3. Pescador pertenece a town (fuera de alcance). Servicios legacy identificados: equipo, afilado, templado, estrellas y maestría; tienda, joyería; tablón, estofado/asado/té/recetas de pescado, secundarias; mapa y bendiciones menor/mayor. El catálogo agrupa recetas FOOD, no ejecuta JS ni aplica precio/buffs/consumo ni se apropia de la autoridad del taller. Prop/marker son propuestas de geometría visual, no coordenadas legacy ni canon.

Rectángulos con RNG local, una apertura de retorno y entrada vecina; posiciones únicas distribuidas sin reemplazo. Todo piso accesible BFS; no colisión en props, NPCs ni nuevos nodos. A conserva gate/travel, economía, UI y escenas; para interacciones más complejas usar get_service/list_for_npc. No cambiar World/Region/Encounter/Campaign.

## Pruebas reales
Godot 4.7.2 en copia temporal:
```sh
godot --headless --path godot-prototype --script tests/interior_core/interior_smoke.gd
```
1024 layouts (256 semillas por interior) + máximo uint32 de cada uno, determinismo, variedad, nueve NPC y 16 servicios, BFS, IDs, tipos, límites, ruta única, copias y RNG global intacto; adulteraciones de segunda puerta, cierre, servicio inválido, solapamiento, muro de desconexión, IDs, tipos y caps. Sin pruebas visuales ni economía/escenas integradas.
