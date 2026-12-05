# Confirmación de actividades con reloj externo

Sobre #89 se reprodujeron cero callbacks entre 0 y 16 ms. La misma sonda ahora exige y obtuvo un callback. La comparación por defecto sigue siendo igualdad íntegra para alijo y presets. Actividades conserva el contenido cotizado y comprueba otra vez la acción contra el reloj actual. Se rechaza retroceso incluso tras releer el proveedor.

Desde godot-prototype ejecutar godot --headless -s para cada script tests/activity_view/{confirmation,test}.gd, tests/build_view/test.gd, tests/stash_view/test.gd y tests/migration_qa/{clock_probe,adversarial}.gd. Seis ejecuciones aprobadas, incluyendo trece variantes de confirmación y una llamada reentrante. Sin perfil real.
