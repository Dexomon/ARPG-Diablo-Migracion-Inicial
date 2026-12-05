# GODOT-028A — regiones de escala semiabierta

Base juego #79 a83c943; incorpora sin modificaciones las vistas B #76–78 y #80 (8dc253c).
Campos 9 m/celda (9× superficie), secundarios 6 m/celda (4×). Las 35 zonas y gates conservan el grafo, la semilla y la autoridad canónica. A añade miembros deterministas: 3 por spawn de campo, 2 por secundario, nunca duplica jefe. Perfiles y recompensas de cada miembro permanecen matemáticamente calibrados; el ritmo global de experiencia y economía aumentará, pendiente equilibrar tras pruebas de juego natural. 
Semilla 713, dificultad 0, niveles mínimos legales: f0 477×531, f1 558×531, f2 477×531, f3 531×504, f4 477×477 m. 725 puntos originales, 1585 actores potenciales.
Decoración B aplicada al mapa real, ambiente único por bioma, elementos de suelo y siluetas fronterizas en lotes MultiMesh; no colisiones falsas. Cámara regional 18 frente a 13 de entrenamiento; enemigos regionales inactivos a más de 32 m si están en idle/chase, sin cancelar impactos en curso ni congelar estados temporales. No es streaming de sectores.
TAB: cartografía local modal y porcentaje sobre celdas transitables; G: mapa de actos; E: entradas. Niebla se conserva al volver a una región durante la expedición. No cambia checkpoint v3 ni se guardan mapas/eventos entre expediciones.

QA (Godot 4.7.2 headless, ensamblado con modelos y núcleos):
- region_gameplay_smoke 45/45 (incluye compañero, niebla, escala, geometría, menú modal).
- region_world_tour_smoke 159/159 (35 regiones físicas).
- encounter_gameplay_smoke 36/36 (perfil y metadatos por miembro).
- world_presentation_view/view_smoke 85446/85446.
Los tests de travesía posicionan al jugador en gates; no miden tiempo de recorrido natural ni FPS con GPU.
Las vistas B de campaña, colección y telegráficos se incluyen intactas pero no están conectadas aún; sitios, actividades del mundo y puertas 028B–031B están en desarrollo paralelo.
Próxima tarea A: conectar las vistas B restantes y las actividades regionales; sistemas de misión y recompensas según autoridad, densidad por sector, rutas de interés, revisión del ritmo de carrera y rendimiento. No prometer mundo abierto sin pantallas ni todos los contenidos finales.
Contrato: contracts/REGION_EXPANSION_API.md.
