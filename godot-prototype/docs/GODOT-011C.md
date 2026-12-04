# GODOT-011C — Mundo regional físico

Fuente #54 7fe97786863f55431696751b6360164849264917 + #55 6e23a2e1196bfd8fb7a020481f3ffdde31a3d204 (los 12 blobs del núcleo B se conservan exactos). B trabaja 012B; C 007A. No cambios al web, Balance, Loot, esquemas ni núcleos.

## Recorrido jugable
F5, elegir personaje, entrar al Refugio, acercarse al arco Camino al mundo (W del minimapa, centro norte) y presionar E. Elegir acto y confirmar presionando su tarjeta dos veces. G abre Atlas de Edran con cinco tarjetas y diagrama de conexiones; sólo cerca de ese arco puede iniciar expedición. Dentro de región: acercarse a los anillos y E. Las puertas llevan a la puerta recíproca exacta, no al centro del destino. Corredores, colisiones, BFS de enemigos, paletas y decoraciones sin colisión, minimapa y marcador. Las tres mazmorras independientes siguen accesibles desde Refugio.

| Acto | Nombre técnico | Acceso |
|---|---|---|
| I | Bosque Maldito | 1 |
| II | Desierto de Ceniza | 15 |
| III | Cumbres Heladas | 29 |
| IV | Ciudadela Caída | 43 |
| V | Abismo Infernal | 57 |

Cada acto: Campos, Cueva, Mina, Casa abandonada, Sótano, Ruinas, Guarida. Los niveles son bandas técnicas de B; no campaña/desbloqueos definitivos. 35 peligrosas + Refugio físico. Cuatro interiores del WorldCatalog todavía no conectados. Guaridas contienen jefe; el resto usa arquetipos matemáticos B. Los actores visuales actuales son modelos provisionales de esqueletos y jefe; B prepara especies/roles. Arte modular y narrativa pendientes.

## Autoridad
RegionSceneBridge prepara B WorldTravel quote + layout validado y perfiles de CombatBridge. Revalida el valor preparado para commit; comprueba proximidad y nivel en Arena. La primera visita congela layout y nivel dentro de banda, mismo seed/dificultad por expedición; vuelve con mismos mapas y sólo enemigos pendientes, no duplica derrotas/recibos. Los movimientos entre regiones conservan vida/pociones/recursos/cooldowns. Advertencia y confirmación cuando hay botín sin recoger; el botín sin recoger se pierde al viajar. Salir por puerta de Refugio completa expedición, reset de mapa al iniciar nueva. R tras derrota regresa al Refugio; Esc guardar/volver al título. No hay viaje remoto ni cambio de clase/expedición/dificultad actual en región; F7/F8 próxima dificultad. F6 y transiciones guardan personaje, no expedición ni descubrimientos. Sin nueva economía.

## Pruebas
Godot 4.7.2 Linux headless con 002E/modelos. REGION_SMOKE de B: 131324/131324 con --require-core, incluye 700 layouts y 1176 perfiles. REGION_GAMEPLAY 35/35 (incluye puerta física, autoridad, nivel, recibo, preparación adulterada, reentrada, HP/poción, duplicación, regreso/derrota), REGION_WORLD_TOUR 159/159 (nivel 70 fixture aislado, teletransporte de prueba a coordenada física de cada puerta, recorre 35 zonas ida/vuelta y cinco accesos de acto; no prueba recorrido humano completo, render o rendimiento). Regresiones: menú inicio 26/26, combate/UI 24/24, secundarios 157/157, refugio/equipo 28/28, clases 140/140, mazmorras 46/46 (421/421).
```sh
godot --headless --path <montaje> --script res://tests/region_gameplay_smoke.gd -- --no-save
godot --headless --path <montaje> --script res://tests/region_world_tour_smoke.gd -- --no-save
godot --headless --path <montaje> --script res://tests/region_core/region_smoke.gd -- --require-core
```
Se conserva instalación directa en play/godot. Revisar controles, presentación, colisiones naturales y rendimiento en Windows.
