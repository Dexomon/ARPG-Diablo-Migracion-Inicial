# GODOT-131B · Consulta mínima de mapas, sitios y eventos para 106A

Base de B `7c349b15d5e78d1746a02c1382db8230855d1198`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/runtime_content_readiness/` y `tests/world_v2/runtime_content_readiness/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Ejecutar `python3 tests/world_v2/runtime_content_readiness/verify.py` en B. En una copia de 106A montar sólo la entrada `consumer.gd` y el smoke. Conservar las rutas de `inventory.json`. En integración de A consultar tras confirmar los puntos visibles y antes de mostrar eventos.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/runtime_content_readiness/smoke.gd

Contra 2dd8ebf98102ac1e3c7ec9fb022608b3c1ee4528 se identificaron 39 archivos idénticos, una divergencia en `activity_rules.gd` preservada de A y una entrada nueva. En un proyecto mínimo con 40 archivos originales de 106A y sólo `consumer.gd` añadido, se validaron 35 casos visibles y 35 ocultos. Los resultados se repitieron en B.

[Contrato y consumo](../contracts/GODOT-131B.md). Pendiente de integración y validación acumulativa de A.
