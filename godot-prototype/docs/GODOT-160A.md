# GODOT-160A.1 · Ingreso y plazas de Amigos

## En PC

Cerrá Godot, respaldá los perfiles y actualizá `play/godot` en GitHub Desktop. Todos los participantes deben ver **GODOT-160A.1** en Esc → Amigos.

1. El anfitrión elige la IPv4 de su LAN o VPN privada y abre su mundo. La opción **Solo esta PC** sirve para dos instancias en el mismo equipo. Para jugar entre equipos hay que elegir otra IPv4.
2. Usá **Copiar invitación** para compartirla en privado. La invitación está oculta al abrir el panel y podés verla a pedido. Cerrarlo vuelve a ocultarla. Cerrar la sala invalida el código.
3. Cada invitado pega la invitación en el primer campo o escribe por separado la IPv4 y el código de diez caracteres hexadecimales. Enter en el código pide ingresar. El menú marca el campo inválido antes de guardar o intentar conectar.
4. El anfitrión ve plazas libres, reservas y segundos hasta el primer vencimiento. La sala admite cuatro personas en total. Si alguien pierde la conexión, esperá hasta 25 segundos desde la detección del corte. La cancelación voluntaria del ingreso libera la plaza cuando el anfitrión recibe la salida.
5. Si no hay respuesta, revisen que el anfitrión mantenga el mundo abierto y que la red privada permita UDP 32151. La invitación no sustituye una ruta de red. No publiquen el código ni expongan el puerto a Internet. La conexión ENet no está cifrada.

## Cambios y compatibilidad

Sobre 159A.1, la solicitud de visita sigue autenticándose por código. Los rechazos de ingreso a Amigos incluyen un identificador de motivo, sin enviar textos libres. El cliente usa mensajes locales y admite el rechazo genérico anterior. El servidor informa de ocupación solo con versión e invitación correctas. Comprueba vencimientos antes de la admisión aunque todavía no corresponda el siguiente latido de red. Las reservas y los perfiles de quienes están reconectando permanecen privados. El mensaje de cancelación viaja en el canal fiable tras la solicitud inicial incluso si aún falta la bienvenida. No se cambia el formato de guardado, el balance ni el cálculo de recompensas.

## Evidencia local

Godot 4.7.2 sin pantalla, Linux, copia de la distribución con los cambios, perfiles descartables. Antes de la corrección se reprodujeron el rechazo genérico y la reserva de una plaza después de cancelar entre la admisión y la bienvenida. Al probar el nuevo menú, la suite de visita detectó que la invitación se borraba al ocultar el panel con la sala activa. Se corrigió y se agregó una regresión.

Pasaron los diez scripts de cooperativo en la ejecución final. Los dos nuevos cubren 46 comprobaciones de ingreso y 31 de interfaz. Se utilizaron conexiones ENet locales. La prueba adelanta el vencimiento de una reserva para aislar el intervalo entre dos latidos. Las mediciones de ancho a 960×540, 1280×720 y 1920×1080 no sustituyen la inspección visual. Desde una copia descartable del proyecto importado, en Bash:

```sh
for t in tests/coop/*.gd; do
  godot --headless --path . --script "res://$t" || exit 1
done
```

Pendiente en Windows con dos o más PC físicas. Revisar portapapeles real, elección de interfaz, mando, desconexión sin aviso, mensajes con versiones distintas y acceso por LAN o VPN privada.
