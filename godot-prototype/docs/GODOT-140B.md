# GODOT-140B · Puestos de nueve habitantes por pueblo

Base de B `3b94f10ab1ac7e3946ba5240c45d40e3e5ae00a0`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/hub_npc_placements/` y `tests/world_v2/hub_npc_placements/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Consultar para planificar el montaje de servicios. No instanciar NPC a partir de los nombres de distrito.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/hub_npc_placements/smoke.gd

500 pueblos con 100 semillas por acto y 4.500 posiciones. Las nueve huellas de cada pueblo son disjuntas y los contactos quedan fuera de las áreas de los puestos.

[Contrato y consumo](../contracts/GODOT-140B.md). Pendiente de integración y validación acumulativa de A.
