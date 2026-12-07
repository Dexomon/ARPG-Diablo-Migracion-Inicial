# Atlas de expansión — planificación, no mapas ejecutables

Cada fila se genera desde los catálogos v1 y una intención de diseño original. Los 5 diagramas muestran conexiones existentes; los patrones muestran bifurcaciones internas propuestas.

[Siete patrones de ruta](route-patterns.svg)

| Prioridad | Región | Llegada / retorno | Ratio de suelo | Hito de orientación |
|---:|---|---|---:|---|
| 01 | r0 · Ruinas · Bosque Maldito | f0 | 1.8–2.2× | Acueducto de las hiedras |
| 02 | h0 · Casa abandonada · Bosque Maldito | f0 | 1.7–2.1× | Galería de los toneleros |
| 03 | m0 · Mina · Bosque Maldito | c0 | 1.7–2.2× | Terrazas del mineral verde |
| 04 | s0 · Sótano · Bosque Maldito | h0 | 1.6–2.0× | Arcos del alambique |
| 05 | l0 · Guarida · Bosque Maldito | f0 | 1.3–1.7× | Piedra de los surcos |
| 06 | f1 · Campos · Desierto de Ceniza | f0 | 1.9–2.2× | Dorsal de cobre |
| 07 | c1 · Cueva · Desierto de Ceniza | f1 | 1.8–2.2× | Venero de arcilla |
| 08 | r1 · Ruinas · Desierto de Ceniza | f1 | 1.8–2.2× | Canal de las losas |
| 09 | h1 · Casa abandonada · Desierto de Ceniza | f1 | 1.7–2.1× | Patio del telar seco |
| 10 | m1 · Mina · Desierto de Ceniza | c1 | 1.7–2.2× | Terrazas del carbón |
| 11 | s1 · Sótano · Desierto de Ceniza | h1 | 1.6–2.0× | Nave del grano |
| 12 | l1 · Guarida · Desierto de Ceniza | f1 | 1.3–1.7× | Estela de la ceniza |
| 13 | f2 · Campos · Cumbres Heladas | f1 | 1.9–2.2× | Cresta de vidrio blanco |
| 14 | c2 · Cueva · Cumbres Heladas | f2 | 1.8–2.2× | Salón de las escarchas |
| 15 | r2 · Ruinas · Cumbres Heladas | f2 | 1.8–2.2× | Arcadas del pedernal |
| 16 | h2 · Casa abandonada · Cumbres Heladas | f2 | 1.7–2.1× | Patio de las pieles |
| 17 | m2 · Mina · Cumbres Heladas | c2 | 1.7–2.2× | Terrazas del cuarzo |
| 18 | s2 · Sótano · Cumbres Heladas | h2 | 1.6–2.0× | Nave de las reservas |
| 19 | l2 · Guarida · Cumbres Heladas | f2 | 1.3–1.7× | Estela del ventisquero |
| 20 | f3 · Campos · Ciudadela Caída | f2 | 1.9–2.2× | Cresta de los contrafuertes |
| 21 | c3 · Cueva · Ciudadela Caída | f3 | 1.8–2.2× | Bóveda de la cantera |
| 22 | r3 · Ruinas · Ciudadela Caída | f3 | 1.8–2.2× | Arcadas del registro |
| 23 | h3 · Casa abandonada · Ciudadela Caída | f3 | 1.7–2.1× | Patio de las bisagras |
| 24 | m3 · Mina · Ciudadela Caída | c3 | 1.7–2.2× | Terrazas del hierro oscuro |
| 25 | s3 · Sótano · Ciudadela Caída | h3 | 1.6–2.0× | Nave de las alacenas |
| 26 | l3 · Guarida · Ciudadela Caída | f3 | 1.3–1.7× | Escudo de piedra |
| 27 | f4 · Campos · Abismo Infernal | f3 | 1.9–2.2× | Cresta de obsidiana |
| 28 | c4 · Cueva · Abismo Infernal | f4 | 1.8–2.2× | Bóveda de las escorias |
| 29 | r4 · Ruinas · Abismo Infernal | f4 | 1.8–2.2× | Arcadas del polvo rojo |
| 30 | h4 · Casa abandonada · Abismo Infernal | f4 | 1.7–2.1× | Patio de los braseros |
| 31 | m4 · Mina · Abismo Infernal | c4 | 1.7–2.2× | Terrazas de la escoria |
| 32 | s4 · Sótano · Abismo Infernal | h4 | 1.6–2.0× | Nave de los crisoles |
| 33 | l4 · Guarida · Abismo Infernal | f4 | 1.3–1.7× | Estela de la piedra roja |

## Fichas por acto

- Bosque Maldito: [plano](act-0.svg) · [fixture de diseño](act-0.json).
- Desierto de Ceniza: [plano](act-1.svg) · [fixture de diseño](act-1.json).
- Cumbres Heladas: [plano](act-2.svg) · [fixture de diseño](act-2.json).
- Ciudadela Caída: [plano](act-3.svg) · [fixture de diseño](act-3.json).
- Abismo Infernal: [plano](act-4.svg) · [fixture de diseño](act-4.json).

Los JSON tienen IDs internos de sitios (incluido secreto), sin ubicación física. No entregarlos a UI antes de descubrimiento. Todo es propuesta planificada; no cambia EXPANDED_MAP_API.
