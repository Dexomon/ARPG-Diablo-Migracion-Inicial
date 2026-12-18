# GODOT-116B · Decisiones y retorno de diez encargos regionales

Base de B `c496513b1e53c254c603aa2770ae4bd0c2c1f726`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/campaign_choice_continuity/` y `tests/world_v2/campaign_choice_continuity/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Requiere 115B. Consultar para la vista del diario de A con IDs elegibles actuales y un historial previamente autenticado.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/campaign_choice_continuity/smoke.gd

20 secuencias completas de decisiones en cinco grafos. Todas las ramas llegan al retorno. Se rechazaron elecciones contradictorias y recibos de otro encargo, y se comprobó la espera sin acceso.

[Contrato y consumo](../contracts/GODOT-116B.md). Pendiente de integración y validación acumulativa de A.
