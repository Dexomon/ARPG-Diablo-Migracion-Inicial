# GODOT-137B · Reanudación de los sesenta encargos de los cinco actos

Base de B `5b1c6aee67c97edd88b0e4ed2f927a6a0ffd68fb`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/campaign_chain_catalog/` y `tests/world_v2/campaign_chain_catalog/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Consultar en el diario después de autenticar el historial externo. Un objeto vacío requiere revisar la traza. `next` vacío dentro de una respuesta válida significa fin de cadena.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/campaign_chain_catalog/smoke.gd

Se recorrieron los 61 prefijos posibles de cero a sesenta encargos y se repitió cada consulta. El verificador rechazó huecos, recibos repetidos, objetivo, orden, confirmación o pueblo incorrectos.

[Contrato y consumo](../contracts/GODOT-137B.md). Pendiente de integración y validación acumulativa de A.
