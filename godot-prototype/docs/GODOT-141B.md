# GODOT-141B · Rutas de llegada, taller, alijo, portal y piedra

Base de B `9e58e06c98df6894459171273400aeefefd1e387`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/hub_service_route_acceptance/` y `tests/world_v2/hub_service_route_acceptance/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. En el directorio verificar el origen real y las áreas ocupadas de la escena antes de consultar.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/hub_service_route_acceptance/smoke.gd

Cinco pueblos sin extras y con dos contactos de prueba explícitos por pueblo. Se verificó que un contacto ocupado y un servicio desconocido impiden la propuesta. No se deduce que haya un alijo o portal activo.

[Contrato y consumo](../contracts/GODOT-141B.md). Pendiente de integración y validación acumulativa de A.
