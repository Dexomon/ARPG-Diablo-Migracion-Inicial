# GODOT-133B · Las aldeas y el reparto de harina en el acto II

Base de B `949b3c5a5a73734085c083ff6ba962097f23c454`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/act2_objective_chain/` y `tests/world_v2/act2_objective_chain/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Requiere el itinerario común de 132B con 117B, CampaignCatalog, WorldNpc y los sitios existentes. La presencia física y la confirmación de progreso corresponden a A.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/act2_objective_chain/smoke.gd

Doce encargos, siete regiones y tres desvíos del acto 2. Verificadas las rutas regionales, la referencia del guardián y el informe final. Rechazados nivel insuficiente, objetivo sin confirmar y desvío oculto.

[Contrato y consumo](../contracts/GODOT-133B.md). Pendiente de integración y validación acumulativa de A.
