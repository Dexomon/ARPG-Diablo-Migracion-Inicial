# GODOT-103B · Regresión de 3.500 mapas y retornos a los cinco pueblos

Base de B `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_regression_pack/` y `tests/world_v2/world_regression_pack/` a la raíz Godot de una copia aislada del montaje. Se requiere 102B. Redirigir la salida estándar y de errores del comando a `serie.log` y ejecutar `node tests/world_v2/world_regression_pack/oracle.mjs serie.log`. Para dividir la ejecución usar los argumentos `-- 0 50` y `-- 50 100` en dos procesos, pasando ambos archivos al verificador. Si falta una semilla o se repite una región falla el conjunto.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_regression_pack/smoke.gd

Godot y el verificador Node validaron 35 regiones × 100 semillas, 9.500 puertas, 500 retornos, 240.133 grupos y 2.499.010 miembros lógicos en la geometría de B. Cero conflictos de reserva Manhattan. Aplicar una reserva cuadrada alternativa señalaría 84.948 coincidencias. `observed.json` registra los totales, sin extrapolarlos al montaje con densidad ampliada.

[Contrato y consumo](../contracts/GODOT-103B.md). Pendiente de integración y validación acumulativa de A.
