# GODOT-138B · Contactos y reentrada frente al diario de campaña

Base de B `e0573006a103913ac8c8bd260d7e195cbabf9e00`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/quest_interaction_fixtures/` y `tests/world_v2/quest_interaction_fixtures/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Montar 137B y usar el snapshot de `scripts/integration/campaign/campaign_session.gd`. Las referencias del diario técnico y del encargo conservan sus IDs separados.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/quest_interaction_fixtures/smoke.gd

Doce contactos del acto I con una sesión de prueba real. Los sitios proceden del mapa, los contactos de personajes y jefe son simulados. Se comprobó reentrada idéntica, distancia, bloqueo y conservación completa del checkpoint original.

[Contrato y consumo](../contracts/GODOT-138B.md). Pendiente de integración y validación acumulativa de A.
