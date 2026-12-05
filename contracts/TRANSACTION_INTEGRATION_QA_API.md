# Secuencia de integración para A

1. Construir el proveedor del personaje activo y una revisión que cubra inventario, Refugio, build y actividad. Enviar sólo vistas de originales verificados.
2. Cotizar con las reglas puras, mostrar cambios y costes conocidos y obtener confirmación.
3. Releer autoridad, comprobar pertenencia, revisión, recibos, capacidad y reloj. Reservar la operación de forma excluyente.
4. Construir candidato completo, persistir atómicamente y recién entonces reemplazar el estado visible. En error conservar original y revisión. Después de recargar, volver a validar recibos.
5. Mantener cooldown y XP ajenos al preset. La pantalla no puede acreditar victoria o conceder recursos.

El harness simula un fallo de escritura con un booleano y la carga mediante copia del último candidato confirmado. Son fixtures, sin adaptador al guardado físico. La función act de cada panel recibe la intención publicada por su contrato y devuelve bool.
