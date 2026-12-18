# GODOT-112B · Pistas y cámaras ocultas de las quince mazmorras

Base de B `87b113e0648d2efb09be7f8b46ce449ab40db7dc`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/treasure_secret_routes/` y `tests/world_v2/treasure_secret_routes/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A debe filtrar las fuentes por región y elegibilidad antes de consultar. Descartar el resultado si falta referencia o recorrido.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/treasure_secret_routes/smoke.gd

Quince pistas distintas con ruta fuera del camino principal y regreso inverso por el mismo suelo. Comprobados bloqueo de la entrada, cambio de personaje y descubrimiento pendiente. Se usaron referencias sintéticas a sitios reales de cada región.

[Contrato y consumo](../contracts/GODOT-112B.md). Pendiente de integración y validación acumulativa de A.
