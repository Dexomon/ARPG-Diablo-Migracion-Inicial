# GODOT-019C · efectos de combate

| Fuente | Regla observada | Estado del port |
|---|---|---|
| main.js:915,932 | fire/poison reemplazan e.poi; 4/6 s y ticks de 0,5 s; multiplicadores 0,25/0,15 de avg × dm | canal compartido, eventos sin daño |
| aplEl, movimiento:241 | ice escribe 3 s de slow; el movimiento consulta slow | marcador; frostnova invoca ice; el texto de congelación no demuestra inmovilización adicional |
| aplEl, EF.curse | shock inmoviliza 0,9 s y el primer temporizador restaura velocidad; void/curse comparten mk, 5/6 s | shock repetido conserva el primer vencimiento; las marcas se reemplazan |
| EF:902–913 | shield sustituye escudo 5 s, ward dura 1+min(p,2) s, haste dura 4+p s | temporización, redondeada al ms; sin alterar stats |
| EF.chain, EF.heal, aplEl.blood | cadena hasta cuatro blancos; curación contextual al lanzar o por sangre | marcadores instantáneos; selección de blancos y vida a cargo del actor |
| Balance v2 powers/sets/gems | los resolvedores validan condiciones y devuelven listas finales; healPerProc es potencial | ninguna segunda aportación, tirada ni curación |
| gameplay-v2/combat.mjs | ventanas de combate y poses dependen de entradas y tiempo | separación de estos estados respecto de las poses y el movimiento |

Diferencia temporal deliberada: el legado descuenta dt y ejecuta como máximo un tick por frame. El reloj externo del núcleo enumera los instantes de [inicio,fin) ordenados por tiempo e ID al avanzar. Los saltos no dependen de FPS. No se afirma paridad cuadro a cuadro con frames omitidos. En dos aplicaciones coincidentes sobre un mismo canal prevalece la última salvo shock. Los IDs son de ocurrencia, no de tipo. Los eventos no conceden recursos ni aplican daño.

Desde godot-prototype ejecutar node tests/effect_core/oracle.mjs y godot --headless -s tests/effect_core/test.gd. Node deriva seis duraciones de aplEl. Godot prueba catálogo, pausas, concurrencia, reaplicación, vencimiento, ticks, IDs repetidos, límites, estados inválidos y avance grande. Cero fallos. Pendiente de A la prueba jugable con actores y presentación.

Regresión de la pila: se repitieron los cuatro oráculos Node y las cuatro suites headless. Desde la raíz, node --test tests/*/*.test.mjs reportó 22 unidades aprobadas, 0 fallidas, 0 omitidas (el ejecutor agrupó por archivo).
