# GODOT-108B · Contactos de puerta y visitas regionales repetidas

Base de B `276663ae5ff748f1259ab7d1d837eff6dc52ddfd`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_transition_fixtures/` y `tests/world_v2/regional_transition_fixtures/` a la raíz Godot de una copia aislada del montaje. Montar 081B, 102B y 107B con sus dependencias. Conservar la instantánea en memoria bajo control de A.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_transition_fixtures/smoke.gd

100 rutas en cinco actos con cuatro contactos cada una. Repetición determinista, abandono tras el primer contacto y rechazo de destino desconocido, frontera antigua, recibo duplicado y alteración de celda, llegada, puerta o contexto.

[Contrato y consumo](../contracts/GODOT-108B.md). Pendiente de integración y validación acumulativa de A.
