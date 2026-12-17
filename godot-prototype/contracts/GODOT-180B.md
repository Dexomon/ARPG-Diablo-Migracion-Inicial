# GODOT-180B · Activación física y revisita de grupos densos

En scripts/integration/world_v2_population.gd, tick obtiene grupos en radio de _nearby_pending. Para probar prioridad de espera, crear un wait_list.gd por visita, anotar cada grupo con size igual al número de filas pendientes y llamar order(nearby,BATCH) una vez por tick, incluso si está vacío. Distancia de entrada al cuadrado. Grupos más antiguos primero, después distancia y clave. Se reinicia al salir de radio. select devuelve sólo claves completas que caben, a título de simulación. A debe conservar la validación Formation.arrange y consumir presupuesto sólo al confirmarse la formación. No aumentar el límite ni modificar el checkpoint.

Para scripts/arena.gd se mide la población por separado con region_population_snapshot. Su selector tiene reglas propias para eventos. No conectar la cola a los eventos de Arena sin conservar sus radios.
