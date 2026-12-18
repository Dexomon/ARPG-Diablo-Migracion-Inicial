# GODOT-172B · Exclusiones de hitos sobre el paisaje regional

Base de B `7a0b5082d2da96e922cf8dcbf19e0834ea5cb5f0`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/act_landmark_clearance/` y `tests/world_v2/act_landmark_clearance/` a la raíz Godot de una copia aislada del montaje.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/act_landmark_clearance/smoke.gd

105 vistas con el paisaje real de 130A.4, 35 zonas por semillas 0, 7 y 42, dificultad semilla módulo 4. 931 repisas del catálogo 083C, cero exclusiones en la muestra publicada y 84 variantes de redistribución comprobadas. El acto I no usa las repisas adicionales de Vistas. Se rechazaron una entrada y reservas inyectadas. Sin medición de oclusión gráfica.

[Contrato y consumo](../contracts/GODOT-172B.md). Pendiente de integración y validación acumulativa de A.
