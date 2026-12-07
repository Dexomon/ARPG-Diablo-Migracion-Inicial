# GODOT-041B — Contenido lógico ampliado
Base #114, contrato EXPANDED_MAP_API sin cambios. Módulo puro, opt-in:
`scripts/map_expansion_content/expanded_map.gd`. No reemplaza v1.
- Refugio: trama fija de seis distritos y diez masas sólidas de edificios,
  cruce, patio de retorno, dos caminos independientes y un enlace transversal.
  9 referencias WorldCatalog, 6 marcadores de actividades/servicios existentes,
  6 motivos ambientales; 0 hostiles, no training (admin de A).
- Campos: núcleo v1 conservado en su coordenada métrica; ala oriental con
  6 claros diferenciados (resina, alisos, casas de linde, mojones, huerto,
  restos del terraplén), un acceso al norte y otro al sur, circuito alternativo
  y travesía. Dos caminos cardinales con interiores disjuntos. Estribos no
  son un puente transitable.
- Cueva: seis cámaras escalonadas (helechos, vetas, sondaje, columnas, descanso,
  depósito), nichos/obstáculos y galerías de tres celdas donde se conectan.
  La anchura nueva depende del suelo v1, no del tamaño bruto (la cueva v1 tiene
  muchos más muros en proporción que un campo). 15 distritos por región,
  9 del núcleo y 6 del anexo. Accesos separados por mitades; no alterar puerta
  al acto siguiente ni añadir una salida a la mina.
- Cada distrito nuevo tiene un motivo ambiental original. Se reubica parte de
  sitios canónicos 028B, se ubican todos los landmarks como puntos de 032B,
  se reservan lugares lejos de rutas y spawns. El secreto conserva su ID
  original; ubicación/definición internas no equivalen a descubrimiento.
  Señales auxiliares sólo en distancias BFS largas; límite 16 features.
- Mitad de bases v1 se traslada por ID a distritos del anexo; conservar
  arquetipo, nivel, orden, seed, difficulty, count y los primeros IDs
  en sus celdas v1. No duplicar cantidad de actores ni recompensas.
  No se afirma equivalencia de packs anteriores: D conserva miembros,
  offsets, perfil y composición/v1.
- Todos los puntos nuevos en piso ancho y fuera de ejes sugeridos, reserva
  puntual Manhattan, sin autoridades de combate/servicio/loot, no colliders.
  Candidato de asentamiento no ocupado. Nombres ambientales no canon nuevo.
## Preflight real Godot 4.7.2 Linux headless
Se ejecutó sonda en copia temporal: semilla 42, nivel 1, dificultad 0,
`generate + metrics` (23 claves y validación canónica):
| Zona | W×H | Área base (m²) | Área útil (m²) | Ratio | Máx distancia POI (celdas) |
|---|---:|---:|---:|---:|---:|
| town | 31×25 | 2500 nominal | 5085 | 2.034 | 11 |
| f0 | 96×56 | 143451 | 295326 | 2.058 | 22 |
| c0 | 72×41 | 17820 | 37764 | 2.119 | 20 |
Sonda adicional: 114 semillas (0..9,42,713,999,uint32 máximo, 100 RNG local
seed 12382) × 4 dificultades × 2 regiones = 912 layouts; nivel 14 en diff
par, 1 en impar. Se midió suelo y distancia BFS; 912/912 generados y dentro
de metas (f0 ratio 2.036–2.088; c0 1.904–2.273; máx 24 celdas ambos).
Esta sonda no reemplaza la suite de alcance/topología/fixtures 042B ni mide
rendimiento gráfico. Reproducibilidad dentro de versión probada. Sin demo de
runtime ni colaboración de D certificada aún; A/D deben integrar, testear
colisiones reales, cámara, carga/streaming, UI, persistencia y ritmo.
