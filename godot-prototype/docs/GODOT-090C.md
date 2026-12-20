# Admin · mapas y niveles

En portada, Opciones → Administración → Admin · Mapas y niveles. Elegir clase, acto, destino, nivel 1–70, dificultad básica y semilla. Se respeta el mínimo regional. El botón de nivel 70 abre el acceso a todas las regiones. No completa misiones, no revela la niebla ni modifica los desbloqueos del personaje real. El laboratorio de combate sigue disponible aparte.

La escena temporal utiliza Expediciones V2 y el catálogo real de 35 regiones y 5 refugios. El nivel del mapa respeta el intervalo de cada acto. La XP adicional del personaje se acredita mediante la curva vigente y recibos de progresión. Esc → Opciones permite subir de nivel en la misma prueba fuera de actividades anidadas o reiniciar con otro destino. Cambiar de mapa por el selector crea otra prueba y descarta la anterior. El tránsito normal conserva la sesión.

Desde una partida con guardado, Esc → Opciones → Admin pide confirmación, exige guardar correctamente antes de cambiar de escena y cierra la sesión normal. En Expediciones requiere un refugio y estado apto para guardar. Para conservar el último checkpoint sin sobrescribirlo, entrar desde portada. En la prueba se deshabilitan tanto la carga como el guardado.

Verificación independiente de datos en tests/integration_qa_v2/admin_destinations.py. Pendiente con A sobre instalación ensamblada, ejecutar tests/integration_qa_v2/admin_exploration.gd con usuario descartable y probar los 5 refugios, zona inicial y final del acto, mapa con jefe, lanzamiento cancelado, cambio de nivel, semilla repetida, guardado rechazado y vuelta a portada sin escrituras de perfil desde Admin.
