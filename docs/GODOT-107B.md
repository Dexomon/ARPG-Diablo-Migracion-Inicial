# GODOT-107B · Rutas internas de los cinco pueblos

Base de B `6e47592f7862a7de9293c4b5d9e906df0edd2659`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/hub_navigation_contract/` y `tests/world_v2/hub_navigation_contract/` a la raíz Godot de una copia aislada del montaje. Requiere las carpetas de 094B y la versión de 095B corregida en 171B. Activar sólo para inspección del directorio antes de crear marcadores.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/hub_navigation_contract/smoke.gd

500 mapas de pueblo con 100 semillas por acto y 4.500 rutas a destinos. Se alternaron entrada y puerta del campo. El smoke verificó suelo y adyacencia cardinal, además del rechazo de servicios y puertas desconocidos.

[Contrato y consumo](../contracts/GODOT-107B.md). Pendiente de integración y validación acumulativa de A.
