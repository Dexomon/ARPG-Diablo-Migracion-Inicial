# GODOT-024A — C asumido por A y ampliación de combate (04/12/2026)
Base #70 + B #74 (#71–74), intactos cuatro núcleos B: 5 paletas/18 props/151 POI, 153 entradas de colección, 5 jefes/20 metadatos, 7 features/6 peces/5 recetas. No son todavía escenas ni recompensas activas. A toma 020C, 021C, 022C, 023C; C pausado por cuota. B continúa 024B–027B vistas modulares.
## Jugable
108 bases / 534 variantes de runa con adaptador inicial (antes 23/18): áreas, dash, proyectiles, fan, heal, shield, zonas fijas/siguiendo actor, buff, chain, ring, barrage, echo, elementos, knock/pull, summon, turret, totem, beam, overload, spiral, absorb, storm, pulse, leap, rain, drain, blades, frostnova, meteoro, salto, agujero negro. No es paridad exacta de mecánica/arte; escala espacial y colisiones Godot explícitas. Equilibrio legacy temporal sobre Balance 2.0 y estimación permanente separada. K muestra tipo/coeficientes aplicables/coste/runa activa; I filtra mochila por rareza y ranura sin vender/destruir. Perfil v3 sin cambios.
## Núcleos
- 020C: 140/700 specs, composición fiel de parámetros y razones pendientes; contrato SKILL_EXECUTION_API.
- 021C: 120 propuestas de balance para nodos reales incluidos 9 engarces, maestrías; no activa stats.
- 022C: alijo 100 IDs candidato, validación ownership y revisión; no transfiere objetos aún. Filtro visual ya conectado en I, filtros avanzados sólo API.
- 023C: presets de skills/Atlas/Paragon, validates, candidates; sin UI/persistencia/aplicación aún.
## QA
Godot 4.7.2 Linux headless: 3642/3642 specs y 4791/4791 ejecución exhaustiva (108 bases, 534 variantes, 198 pendientes rechazadas sin gasto); 13/13 efectos sobre actor real, DOT, echo una vez, zonas, torretas y limpieza; 429/429 propuestas, 761/761 alijo/filtros, 63/63 presets, 6/6 filtro UI. B reejecutado 1385+653+1542+13642=17222/17222. Regresión: skill 94/94, encuentros 36/36, atlas 44/44, clases 139/139, combate calibrado 27/27, perfiles 24/24, UI combate 24/24, refugio 28/28, regiones 35/35, tour 159/159, mazmorra 46/46, menús 157/157. Resonancia requiere JSONL generado (no incluido distribución). 
## Pendiente
32 bases y 166 variantes, incl. 7 definitivas, channel/charges, orbit, mark detonante, boomer, recall, charge, contagio. VFX específicos/animaciones, pruebas naturales/PC y ajuste balance. Ataque velocidad temporal puede superar APS base cap sin alterar stats permanentes (piloto de buff legado, revisar). Candidatos alijo/presets aún no transaccionales. B vistas, campaña y endgame se integran después.
