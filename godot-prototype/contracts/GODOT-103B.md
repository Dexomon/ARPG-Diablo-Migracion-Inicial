# GODOT-103B · Regresión de 3.500 mapas y retornos a los cinco pueblos

`regression.gd.check(m)` recibe el mapa completo generado por `scripts/world_v2/integration_fixtures/world_fixture.gd`. Rechaza grupos fuera de 6–15, IDs duplicados, conexiones sin inversa o fallos de suelo y reserva. `roundtrip(m,hub)` comprueba recibos sintéticos de ida y vuelta con 102B. Uso exclusivo en QA de A. No genera actores ni autoriza viaje.
