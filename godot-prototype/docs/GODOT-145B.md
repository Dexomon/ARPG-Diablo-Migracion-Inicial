# GODOT-145B · Cacerías por grupo con comprobación de élite y bajas

Base de B `951ce3f45c9d78658490f5fd33b438406ed12fb9`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_hunt_events/` y `tests/world_v2/regional_hunt_events/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega con las dependencias acumuladas. A debe validar el conjunto de IDs del mapa y visita actuales. No importar las élites de campaña V1 para completar la plantilla del primer acto.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_hunt_events/smoke.gd

Cinco rastros propuestos. Con semilla 42 y dificultad 3 hubo grupos aptos en cuatro campos. El bosque f0 sólo genera perfiles ordinarios, por lo que su cacería permanece oculta. Se comprobó que sin élite no hay selección y que sin evidencia no se aprueba el resultado.

[Contrato y consumo](../contracts/GODOT-145B.md). Pendiente de integración y validación acumulativa de A.
