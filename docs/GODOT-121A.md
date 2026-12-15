# GODOT-121A — Envelope integral y journal de expedición
Base: 120A 44dbbe42bd61201c453554f6a8e819c74602cbcd.

- edran-v2-complete-expedition-1 reúne viaje, recibos/personaje, niebla, eventos, actividades, diario y jugador. Todas las secciones deben validar antes de construir candidatos; una sección ausente invalida el conjunto.
- Verifica semilla, dificultad, nivel y cada recibo de baja regional contra la geometría, miembro, arquetipo y contexto congelado. Recompensas y mundo se restauran juntos.
- Guarda HP, posición/orientación transitables en el refugio, resistencia de carrera, recuperación, recurso, recarga de poción y modo de ataque. Sólo captura jugador vivo y estable, sin acciones, vuelos, efectos ni habilidades en recarga; evita reiniciar recargas al cargar.
- Journal local de dos slots con checksum, directorio user://edran-world-v2-expedition separado del journal de personaje y legacy, relectura semántica, fallback y protección del último slot válido. No sobrescribe otro directorio.
- Smoke con combate, viaje, captura real, reconstrucción de actor, rechazo de payload parcial/alterado, escritura y fallback en directorio de prueba aislado.
- El checkpoint completo aún no reemplaza el botón de guardado ni instala escena activa. Se habilita tras prueba de motor y posterior integración de menú/restauración. No se modifica el guardado anterior.
