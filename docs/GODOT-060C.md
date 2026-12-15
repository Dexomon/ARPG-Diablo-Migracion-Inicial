# GODOT-060C · Oficios del refugio V2

Sobre #389. **Herrero** abre las recetas, el reciclaje y las mejoras de estrella. Desde ahí se llega a los afijos y la reforja del taller avanzado. **Joyero** permite elegir destino, combinar, extraer y añadir engarces. El inventario V2 muestra las gemas sueltas y permite saltar directamente a la selección del joyero al estar en un refugio. En expedición, el acceso explica dónde ir.

Los tres paneles reutilizados son los de la arena. Reciben las mismas instancias de inventario y taller de WorldV2Rewards. Las operaciones usan las validaciones de coste, capacidad, piezas favoritas y equipo de WorkshopAuthority. Cambiar de servicio mantiene bloqueados los controles y cierra la cotización anterior. Al salir se reintenta el botín pendiente. El guardado sigue siendo manual y exclusivo del personaje V2.

## Validación pendiente con A y Dexo

- Con botín activado, fabricar una pieza y contrastar materiales, oro y mochila antes y después. Marcar favorita, intentar reciclar, quitar la marca, reciclar otra pieza y recuperar espacio. Revisar la entrega de botín pendiente.
- Abrir la pestaña de afijos desde el herrero, solicitar coste y cancelar. Verificar que la pieza, el saldo y las gemas se mantengan. Repetir confirmando y revisar coste e historial.
- En el joyero, combinar los tres rubíes de entrenamiento de igual rango, elegir un objeto compatible, añadir hueco si hace falta, engarzar y extraer. Verificar que la gema se mueva sin duplicación. Comparar las estadísticas con la pieza equipada.
- Pulsar una gema en la mochila, comprobar la selección por ID, volver al inventario y cerrar. Repetir fuera del refugio y durante una fisura para verificar el bloqueo. Viajar y cambiar de personaje para descartar botones o referencias de la expedición anterior.
- Guardar y cargar el personaje V2. Contrastar equipo, afijos, mejoras, gemas y saldos. No usar cuentas de campaña.

Revisión estática de rutas y cambios. Por instrucción del usuario no se ejecutó Godot. Pendientes ejecución, foco, escalas, entrada y efecto observable en estadísticas.
