# 095B · Diagnóstico de geometría para B181

Esta prueba corresponde al mapa interno de World V2. El teletransportador y la campaña normal se verifican por separado. No se cambiaron permisos de viaje, archivos del generador, rutas esperadas ni pruebas oficiales para obtener estos resultados.

## Qué falla en la comparación

Godot 4.8 en Linux sin ventana. Se verificaron los 49 archivos de prueba, dependencias estáticas y referencia utilizados localmente contra el manifiesto de 148A.1. La comparación de `Acceptance.project` utiliza semilla 7, nivel mínimo del acto y dificultad 2. La referencia de control es la del [diagnóstico 145A.1](GODOT-145A.1-095B.md). Se contrastó el resultado actual con el registro completo de las 40 proyecciones anteriores. Las 40 coinciden con aquel registro del juego con las patrullas adicionales.

Con las patrullas actuales, 27 de 40 firmas coinciden con la referencia histórica sin esas patrullas. Cambian 24 trazados de 13 zonas. En 23 cambia el itinerario pero se mantiene la longitud mínima. El trayecto de f3 a h3 pasa de 88 a 92 pasos. Una comprobación independiente de 120 caminos en las 32 regiones aceptadas verificó continuidad, distancia mínima, extremos y retorno. Las cinco proyecciones de refugios mantienen sus referencias.

Las coordenadas se indican como (x, y). Cada camino parte de la piedra, incluso cuando el destino es la entrada. «Primer cambio» compara el primer par de casillas distintas. La columna siguiente señala la primera casilla de la ruta antigua actualmente ocupada por una criatura. Pueden ser distintas porque el desvío empieza antes de llegar al obstáculo.

| Origen | Destino | Primer cambio | Ocupada | Pasos |
|---|---|---|---|---|
| f0 | h0 | (92, 36) → (91, 37) | (92, 37) | 120 → 120 |
| c0 | m0 | (49, 32) → (48, 33) | (49, 32) | 76 → 76 |
| m0 | r0 | (24, 43) → (23, 44) | (24, 45) | 81 → 81 |
| s0 | l0 | (22, 8) → (21, 9) | (22, 8) | 86 → 86 |
| s1 | r1 | (26, 35) → (27, 36) | (26, 34) | 52 → 52 |
| f2 | f3 | (19, 61) → (20, 62) | (25, 60) | 43 → 43 |
| f2 | hub/act-2 | (19, 61) → (20, 62) | (25, 60) | 80 → 80 |
| f2 | r2 | (19, 61) → (20, 62) | (25, 60) | 125 → 125 |
| h2 | s2 | (25, 36) → (26, 37) | (31, 35) | 54 → 54 |
| l2 | s2 | (44, 19) → (43, 18) | (44, 19) | 47 → 47 |
| f3 | h3 | (26, 22) → (25, 21) | (96, 22) | 88 → 92 |
| c3 | entrada | (10, 34) → (9, 35) | (10, 34) | 13 → 13 |
| c3 | f3 | (10, 34) → (9, 35) | (10, 34) | 19 → 19 |
| c3 | m3 | (10, 34) → (9, 35) | (10, 34) | 56 → 56 |
| c3 | s3 | (10, 34) → (9, 35) | (10, 34) | 60 → 60 |
| h3 | f3 | (20, 35) → (19, 36) | (20, 40) | 13 → 13 |
| h3 | m3 | (23, 35) → (22, 36) | (24, 35) | 54 → 54 |
| h3 | r3 | (23, 35) → (22, 36) | (24, 35) | 61 → 61 |
| m4 | entrada | (15, 45) → (14, 46) | (15, 46) | 12 → 12 |
| m4 | c4 | (15, 45) → (14, 46) | (16, 45) | 18 → 18 |
| m4 | s4 | (15, 45) → (14, 46) | (16, 45) | 65 → 65 |
| s4 | entrada | (46, 8) → (45, 9) | (47, 11) | 14 → 14 |
| s4 | h4 | (46, 8) → (45, 9) | (47, 11) | 20 → 20 |
| s4 | m4 | (46, 8) → (45, 9) | (47, 11) | 69 → 69 |

## Entradas sin recorrido en el caso fijo

Estas tres negativas también aparecen en el control histórico. Se usó una búsqueda de coste mínimo que cuenta primero casillas ocupadas y luego pasos sobre suelo transitable. La tabla muestra un ejemplo mínimo. Un camino que atraviesa una casilla ocupada sirve para diagnosticar el bloqueo, no para habilitar viajes.

| Zona | Entrada | Piedra | Mínimo de celdas ocupadas | Celdas del ejemplo |
|---|---|---|---:|---|
| h0 | (13, 13) | (8, 8) | 3 | (13, 8), (12, 8), (11, 8) |
| c1 | (14, 40) | (16, 30) | 1 | (21, 28) |
| c2 | (14, 43) | (7, 38) | 3 | (10, 41), (9, 41), (8, 41) |

Empezar con c1 y el miembro `pack-v2/c1/14/8`. Ensayar la reserva de un corredor antes de poblar, verificando accesos a todas las puertas. En c2 las tres casillas del ejemplo ya aparecen ocupadas en el mapa base. Para una migración, conservar los identificadores y el estado de las partidas existentes. Separar cualquier cambio de versión del generador de la actualización de referencias.

## Barrido independiente

El bloque de semillas del test se ejecutó aparte para que el primer fallo de firma no ocultara los demás resultados. La comparación oficial sigue pendiente de resolución. Para cada una de las 35 zonas, ejecutar `Acceptance.probe` en las semillas 0 a 29 con nivel mínimo y dificultad igual al resto de dividir la semilla por cuatro. Se generaron 1.050 mapas y se realizaron 1.050 búsquedas. En 976 casos hay ruta válida, 65 rechazan la entrada y 9 rechazan el retorno. Al ocupar intencionalmente la piedra, los 1.050 casos devolvieron `waypoint_occupied`. Los casos válidos conservan el viaje deshabilitado.

| Zona | Semillas sin entrada | Semillas sin retorno |
|---|---|---|
| f0 | — | 17, 18, 27 |
| h0 | 7, 14, 18, 25 | 3, 4, 23 |
| l0 | 19 | — |
| r0 | 1, 2 | — |
| s0 | 11, 12, 15, 25, 28 | — |
| f1 | 9 | 10, 11, 15 |
| c1 | 2, 7, 15, 21 | — |
| m1 | 21 | — |
| s1 | 3, 13 | — |
| f2 | 6, 14, 15, 18, 27 | — |
| c2 | 2, 7, 21 | — |
| h2 | 0, 8, 28 | — |
| r2 | 10, 18 | — |
| m2 | 21 | — |
| f3 | 18, 19, 26 | — |
| c3 | 5, 28 | — |
| h3 | 3, 4 | — |
| l3 | 28 | — |
| r3 | 2, 23 | — |
| m3 | 27 | — |
| s3 | 25, 26, 27 | — |
| f4 | 0, 3, 11, 14, 19, 22, 25, 29 | — |
| c4 | 14 | — |
| h4 | 8 | — |
| l4 | 8, 23 | — |
| r4 | 2, 22, 27 | — |
| m4 | 26, 29 | — |

Los 74 rechazos son respuestas admitidas en el barrido. No son 74 fallos de la partida normal. Para aceptar un cambio de geometría, repetir primero las 40 comparaciones, comprobar los desvíos con un recorrido independiente y ejecutar el barrido con el motor de CI. Mantener la expectativa antigua disponible para las partidas de la versión correspondiente.
