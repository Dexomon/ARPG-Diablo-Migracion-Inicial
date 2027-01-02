# Edran · Abrir tu partida y visitar a un amigo

Guía para **GODOT-157A.1**. Todos los jugadores deben actualizar a la misma versión. Reemplaza el flujo de sala de la guía 155A. Entrá con **Continuar** o **Personajes**. Podés jugar solo todo el tiempo que quieras. **Entrenamiento en pareja** sigue como práctica independiente con personajes temporales.

## Actualizar en Windows

1. Con el juego cerrado, guardá una copia de `%APPDATA%\Godot\app_userdata\Edran - Godot Prototype`. Cada usuario tiene su propia carpeta de personajes.
2. En GitHub Desktop elegí **play/godot → Fetch origin → Pull origin**. En Godot abrí el proyecto de siempre y ejecutá con F5. Verificá la versión en **Esc → Amigos**.
3. Si distribuís el juego, exportá de nuevo a una carpeta limpia y arrastrá `Edran.exe` a [Empaquetar-Edran.cmd](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/play/godot/tools/windows/Empaquetar-Edran.cmd). Para armar el paquete necesitás Python 3.8 o superior. Compartí el ZIP completo en privado.
4. Tus amigos cierran Edran y extraen ese ZIP en la carpeta habitual de instalación, conservando la carpeta de versión anterior. Aceptan reemplazar `Jugar-Edran.cmd` y lo abren. La distribución del ZIP sigue siendo manual. Nunca copies guardados de una persona a otra.

## Abrir tu mundo

- Entrá con un personaje guardado. Buscá un lugar seguro. Abrí **Esc → Amigos**, elegí la dirección IPv4 que compartís con los demás y pulsá **Abrir a amigos**. El mundo se mantiene en marcha incluso con los menús abiertos.
- Usá **Copiar invitación** y enviá la línea completa por privado. Podés volver a jugar en el acto y consultar la invitación más tarde en el mismo menú. Hay lugar para vos y hasta tres invitados.
- Cuando quieras seguir solo, pulsá **Cerrar a amigos y seguir solo**. Los invitados vuelven a su refugio. Tu mapa y tu diario siguen donde estaban. Para invitar otra vez volvé a abrir y compartí el nuevo código.

## Visitar a otro jugador

- Desde tu partida normal, abrí **Esc → Amigos**, pegá la invitación en **IPv4 o invitación completa** y pulsá **Unirme con mi personaje**. Se guarda tu héroe antes de conectar. Si la invitación falla, conservás tu partida.
- Aparecés en la entrada de la zona del anfitrión. Mirá el indicador del grupo. Para compartir combates usen la misma zona. Si cambian de lugar, sigan la misma ruta. El anfitrión lleva las conversaciones que hacen avanzar el diario. Las bajas del grupo en la zona suman a la misión activa cuando corresponda.
- El mapa y los objetivos que ves son los del anfitrión. Mantenés tu equipo, tu botín recogido y tu XP. Los enemigos que ya murieron antes de entrar no dan XP. Elegí **Esc → Amigos → Volver a mi refugio** para retomar tu propia partida. Se preservan tu diario, tus viajes desbloqueados y tu dificultad. La sesión de mapas es temporal como en el juego individual.
- Cada integrante adicional aumenta un 55 % la vida de enemigos comunes, un 85 % la de jefes y un 8 % el daño respecto del valor individual. Se incorporan refuerzos en grupos itinerantes elegibles. Si alguien se va, se ajustan las estadísticas y los refuerzos ya generados quedan en el mapa.

## Conexión y límites

- Usen la misma versión y la misma red local o VPN privada de confianza. `127.0.0.1` sirve solo en la misma PC. Revisen el permiso de Edran para UDP 32151 en la red privada. El código controla la entrada, el transporte no cifra los datos. No publiquen el puerto ni la invitación.
- Las invitaciones nuevas se admiten desde refugios, interiores, pueblos y regiones. Salgan de una mazmorra activa antes de invitar o unirse. Admin y modos sin guardado quedan fuera. El anfitrión debe mantener la partida abierta.
- Si hay un corte, mantené el juego abierto. Hay una reserva de 25 segundos a partir de la detección. Se intenta recuperar la misma visita. **F10** permite abandonar el reintento. Si la conexión termina, volvés a tu refugio. Guardá con **F6** si aparece un aviso de error.
- La invitación funciona en una red alcanzable. No hay directorio de amigos, servidores públicos ni cambio automático de anfitrión.


## Diario y avisos durante una visita

Abrí **J** y elegí **Consultar ruta y amenazas** en el objetivo activo de combate. Si alguien suma una baja para el mismo objetivo, vas a seguir viendo el enemigo que elegiste. Al cambiar de objetivo, abrí la nueva guía. En combate, el aviso del enemigo seleccionado calcula tu posición aunque esté apuntando a otro jugador. “Fuera de área” solo describe ese ataque.
