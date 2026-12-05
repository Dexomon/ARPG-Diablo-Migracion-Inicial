# GODOT-032B — Hitos y asentamientos candidatos

Base #86. Revisión WorldCatalog/RegionCatalog, campaña 015B, POI 020B y sitios 028B. Biblia 01-decisiones, 03-geografia-candidata, 03-pueblos-y-ciudades y GUIA-AGENTES: Edran tiene asentamientos REG/AS con oficios, rutas, mercados y arquitecturas; las zonas técnicas no equivalen a esos lugares. Por eso los 80 hitos son propuestas originales separadas (80 nombres, 8 kinds, 5 biomas, 35 regiones). Ningún mercado activo, ciudad, culto, NPC, gate, acceso o dato histórico nuevo; los motivos de puente no instauran conexión. Diferenciación por material y silueta (resina/raíces, arcilla/cobre, hielo/cuarzo, dovelas/pizarra, basalto/obsidiana). Catálogo de identidad para arte posterior, no mallas ni simulación.

Planifica huellas cuadradas conservadoras, reserva accesos, compara conectividad con y sin huellas, omite cuando el presupuesto de búsqueda se agota. A conserva layout, colisión, proyección y autoridad. Consulte LANDMARK_API.

Godot 4.7.2, `godot --headless --path godot-prototype --script tests/landmark_core/landmark_smoke.gd`: 94248/94248; 140 layouts (35 regiones × 4 dificultad/semillas), 318 colocaciones, 2 omisiones explícitas; conectividad independiente, tipos/IDs/copia/orden, pisos, distancias y rechazos. No prueba jugabilidad ni vista gráfica.
