# GODOT-178B · Orden de integración y verificación de dependencias de B

Base de B `5f3dce3592fe1ebb7ee6099034e1d06b5601bc9c`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/priority_b_integration_handoff/` y `tests/world_v2/priority_b_integration_handoff/` a la raíz Godot de una copia aislada del montaje. Montar primero 171B a 177B como indican sus informes. En la rama de B sin A, añadir -- --b-only al comando para cotejar sólo los archivos de B.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/priority_b_integration_handoff/smoke.gd

Se cotejaron siete bloques con 17 archivos propios o compartidos y 272 archivos en el conjunto de dependencias. Sin conflictos en el montaje aislado. La verificación local de B también pasó. git apply --check y la aplicación de prueba en una copia limpia de 130A.4 fueron satisfactorias. La verificación del manifiesto no sustituye las pruebas individuales.

[Contrato y consumo](../contracts/GODOT-178B.md). Pendiente de integración y validación acumulativa de A.
