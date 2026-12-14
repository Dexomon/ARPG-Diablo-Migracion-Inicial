# GODOT-118A — Niebla y eventos regionales persistentes
Base exacta: 117A b78b2836fbb51a4a558be0740e85e2d703a20a95, play befc921064ee01cf16c5f0d7ed9d70767a273322.

- edran-v2-exploration-1: mapa de zonas visitadas, dimensiones canónicas y runs ordenados de índices lineales de celdas reveladas. Mantiene paredes vistas y pisos descubiertos; no revela regiones nuevas ni convierte niebla en prueba de objetivo. Rechaza regiones no visitadas, geometría incompatible, solapamientos y cantidades fuera del mapa.
- edran-v2-regional-events-1: registro y reloj de simulación de eventos locked/success/failure. Valida sitio, zona y semilla, reconstruye las hojas JSON y reproduce el reducer canónico; cada derrota de evento debe corresponder a una derrota regional del mismo viaje. No restaura eventos activos ni premios. Adapter admite instalar en objeto fresco antes de bind; no sustituye un registro activo.
- Smoke de combate real en campamento, viaje al refugio, serialización, alteración de datos, instalación y regreso con niebla y campamento conservados.
- No escribe archivos ni modifica el checkpoint de personaje existente. Falta reunir todos los payloads con actividades, diario y perfil en un guardado atómico. QA motor pendiente hasta gate.
