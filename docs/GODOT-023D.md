# GODOT-023D — servicios y rendimiento (candidato)
Base #162 8ce69ead0c1462ba5e7641c181d4de8a7cd6008c. Cinco señales SVG originales para servicios canónicos, soporte de 5 biomas y fallback texto. Adaptador de lectura #158 y harness separado de arena. Oracle V8 sobre registro real #155 integrado en #157: 4326 comprobaciones aprobadas, 18 modelos/4 tamaños/2 LOD/2 poblaciones lógicas; 10 comprobaciones básicas de SVG. Tabla de estimaciones estructurales (NO drawcalls ni FPS):
| Previews | LOD0 tris | LOD1 tris | LOD0 primitivas | LOD1 primitivas |
|---:|---:|---:|---:|---:|
| 32 | 38962 | 18148 | 489 | 477 |
| 64 | 78356 | 36444 | 978 | 952 |
| 128 | 157736 | 72760 | 1945 | 1896 |
| 256 | 314668 | 145162 | 3890 | 3788 |
No hay Godot ni GPU en el entorno D, por tanto smoke, importación, latencia, memoria, FPS, medición real de drawcalls y limpieza runtime pendientes; no afirmar benchmark ejecutado. Harness usa previews, no combate; 640/832 lógicos son fixtures. CORE-023/038 y backlog permanecen pendientes. C/A ejecutar en copia aislada, verificar 049A y #158 separadamente. 

Revisión adicional: 80 comprobaciones independientes del fixture remoto, sumas LOD, IDs ServiceCatalog y SVG; dos estaciones decorativas originales, smoke ampliado y harness usa ambas más sector 019D. No pruebas de Godot ejecutadas. Se corrigió previewCount para reportar instancias efectivas aunque falle el spawn de prueba.
