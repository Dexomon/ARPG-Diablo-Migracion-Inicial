# GODOT-040B — Propuesta de escala y navegación
Base exacta #112, referencia de admin #113. A conserva UI y autoridad; D
renderer, transición, streaming, colisiones y minimapa. EDRAN original.
## Plan de los tres mapas
| Zona | Referencia #112 | Propuesta | Identidad |
|---|---|---|---|
| town | 50x50 m nominal, 11 marcadores (training pasa a admin #113) | 31x25 celdas de 3 m, 93x75 m brutos; 2x suelo nominal aprox. | Plaza de la Cal, barrio de oficios, patio de derroteros, huerto protegido, arco de llegada; al norte selector exterior |
| f0 | v1 53..59 × 53..59, 9 m | mantener núcleo + ala este con seis claros, anillo de rutas y dos conexiones al núcleo | Corona de alisos, hondonada del musgo, patio de resina, restos de estribos, refugio y puesto de camino; señales, secreto discreto |
| c0 | v1 41..47 × 41..47, 6 m | mantener núcleo + dos galerías alternativas y salas de trabajo a este | Bóveda de helechos, estratos, marcas de sondaje, descanso y enclave de cartógrafos; desvíos entre columnas, sin gate nuevo |
La identidad de los hitos existentes procede de 028B/032B; nuevos rótulos son
propuestas, no nuevo canon. No declarar asentamiento habitado si no hay NPC
autorizado. La elección preserve/share y el secreto de 037B no se revelan en
mapa inicial. Opcional explorar antes de volver al camino, no obligar a dar
una vuelta por todos los lugares. No añadir daño, XP, botín ni actores.
## Criterios
Área útil en celdas de piso y metros, ratio objetivo 1.7–2.4, distancias BFS,
dos alternativas con interiores disjuntos y enlaces a ambas mitades. La
población hostil no se duplica: redistribuir IDs de bases, con D conservando
alas y A vinculando élites/recibos. La densidad de combate inicialmente
disminuye por superficie, intencionalmente, para probar ritmo y evitar
cambiar economía sin aprobación. Densidad de orientación se mide con puntos
de interés no sólo decoración. No añadir área inaccesible como superficie útil.
Refugio seguro, opción world en norte, i0..i3 existentes, Cubo, taller y actividades
ya existentes; test arena sólo admin.
## Fixture de interfaz
`fixtures/040b-interface.json` es un ejemplo esquemático de proyección para D,
no layout válido ni resultado real de generación. 041B implementa; 042B genera
fixtures reales comprobados. Ver EXPANDED_MAP_API.md. No modificar contratos
v1; fallar cerrado y conservar fallback.
