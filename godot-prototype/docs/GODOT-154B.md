# 154B por C · Pistas ligadas a una visita

Sobre #533. Se reutilizan las pistas de 35 zonas y 15 mazmorras. Si cambia la visita, el personaje o el mapa, la inspección anterior deja de servir. Una inspección de mazmorra no sustituye una inspección regional.

Ejecutado `python3 -B tests/world_v2/secret_discovery_evidence/receipts.py`. Modelo independiente de la estructura de recibos, 400 entradas válidas y 9600 alteraciones rechazadas. Incluye campos ausentes, duplicación de recibo, errores de identidad, semilla decimal equivalente y datos de posición o recompensa añadidos. No ejecuta el generador de mapas. El oráculo previo `node tests/world_v2/dungeon_secret_routes/oracle.mjs` completó 450 casos y 4500 controles.

Pendiente con A `godot --headless --path . --script res://tests/world_v2/secret_discovery_evidence/smoke.gd`. Prepara 210 pares de integración con 112B. Confirmar también la rama regional con la prueba de criptas de 155B. Sin conexión al diario o a guardados.
