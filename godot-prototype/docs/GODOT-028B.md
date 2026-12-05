# GODOT-028B — Open world discovery content
Base #80 8dc253c2689950fda45636b3441abccb16f42294; 35 regiones de REGION_API,
5 campos×12 y 30 secundarias×8 = 300 sitios descriptivos originales.
Ocho kinds; temas, nombres y espacios diferenciados por bioma/kind, no
canon narrativo. WorldCatalog y POI 020B conservan sus IDs; gateId vacío
porque ningún umbral ornamental es paso real. Enclaves sin NPC/secretos
sin premio. Planner distribuye por 9 sectores con reserva de 3 celdas
Manhattan, sin modificar layout ni escala de A.
Godot 4.7.2 headless: `godot --headless --path godot-prototype --script tests/open_world_content/content_smoke.gd`
258833/258833; 420 mapas (35 × 3 seeds × 4 dificultades), 3600 ubicaciones
y 0 omitidas en muestra. IDs, coincidencia catálogo, separación y suelo,
determinismo/copia y rechazos adversariales. No pruebas de gameplay físico,
espacio de actores expandidos ni aceptación gráfica. Ver contrato.
