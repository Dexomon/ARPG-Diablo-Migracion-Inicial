# GODOT-145A — Red normal de Edran y recuperación de eventos locales

Base 144A: `7a4f4fad9297a5d54dc10364742884fc4afcf76f`. Expedición/World V2 sigue suspendida; ningún flujo de este bloque requiere Expedición.

## Jugabilidad
- 25 pueblos existentes, 5 piedras de campo y 5 refugios regionales (35 destinos). Cada pueblo tiene una piedra física señalizada, al costado, con camino libre desde la entrada. E activa la piedra y abre el mapa, G abre el atlas; viaje desde piedra/refugio autorizado, no desde combate.
- Pestañas Pueblos y refugios (mapa esquemático por acto, distintos destinos y estado) y Rutas del mundo (vista histórica). No es un mapa geográfico a escala. Selección bloqueada hasta descubrir destino y cumplir acceso normal. El refugio regional queda accesible tras descubrir una piedra o pueblo del acto. H/retorno/derrota llevan al refugio del acto actual.
- Nombres y ambientaciones de cinco refugios, reutilizando arquitectura y servicios, alijo compartido; nombres de trabajo sujetos a biblia/Z. No son cinco mapas urbanos completamente distintos.
- Descubrimientos persistentes de hasta 29 destinos nuevos en el perfil; conservación de piedras existentes. Admin desbloquea para pruebas normales sin guardar; mismo actor, inventario y sesión. No habilita progresión de campaña por sí mismo fuera de las reglas existentes.
- Cuatro familias nuevas/recuperadas en 145 sitios: rescate (3 viajeros), investigación física de ruinas, descifrado de secretos, reconocimiento de rutas. Se usan contacto real, objetivos físicos y estado de evento; recompensa única de la instancia. Bendiciones tienen estado separado. Enclave/mercader superpuestos: primer E ofrece evento; luego permite comerciar.
- No activar cadenas, misiones ni variantes experimentales de World V2 por el solo hecho de estar en datos. Inventario y próximos pasos: [GODOT-145A-EVENTOS-PENDIENTES.md](GODOT-145A-EVENTOS-PENDIENTES.md), [CSV](GODOT-145A-EVENTOS-INVENTARIO.csv).

## Pruebas
- `settlement_transit_a.gd`: 25 comprobaciones.
- `settlement_events_a.gd`: 722 comprobaciones (35 regiones/300 sitios, 600 ubicaciones con dos semillas, cuatro nuevas familias, rescate, bendiciones, repetición).
- `events_smoke.gd`: 19078 comprobaciones; `families_smoke.gd`: 24; regional gameplay: 72; Admin normal: 41.
- Tour completo de las 25 aldeas y 5 refugios, caminos de salida a piedra y mapa a 960×540, 1280×720 y 1920×1080: ver suite `settlement_network_tour_a.gd`. Las pruebas headless no sustituyen playtest visual/manual ni validación narrativa.
