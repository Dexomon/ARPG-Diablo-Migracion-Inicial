# Edran en pareja · Guía de prueba para Windows

**Objetivo de la primera beta** — Dos personas en un patio de entrenamiento con las siete clases de Edran, tres oleadas y un jefe. Cada uno controla a su héroe. Se pueden repetir los combates sin salir. El anfitrión hace de servidor mientras juega. No se abre un servidor permanente.

Los héroes de esta sala son temporales y usan las habilidades iniciales de entrenamiento. Los personajes de campaña continúan en cada PC. La sala no importa sus objetos ni concede experiencia o botín. Expedición permanece desactivada.

## Preparar el juego

- **Dexo** — Cerrá el juego y actualizá [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/play/godot) con Fetch origin y Pull origin en GitHub Desktop. Abrí el proyecto habitual y usá F5 para comprobar que en la portada aparece Cooperativo. Se puede alojar desde el editor.
- **Para compartir** — Exportá de nuevo para Windows como Edran.exe en una carpeta vacía fuera del proyecto. Verificá la versión en el menú Cooperativo. Seguí [las instrucciones de empaquetado](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/play/godot/tools/windows). Arrastrá el EXE sobre tools/windows/Empaquetar-Edran.cmd. Necesitás Python 3.8 o posterior solo para crear el ZIP. El script comprueba el ZIP, muestra su SHA-256 y no lo sube a Internet. Compartilo por un canal privado.
- **Amigo** — Cerrá el juego anterior. Extraé todo el ZIP en una carpeta local como Juegos\Edran. Abrí Jugar-Edran.cmd o el Edran.exe de la nueva subcarpeta. No necesitás Python, GitHub ni Godot. Abrí los archivos únicamente si confías en quien te los pasó.
- **Actualizaciones** — Extraé cada ZIP nuevo en esa misma carpeta de destino. Reemplazá Jugar-Edran.cmd y dejá la carpeta del juego anterior intacta. El acceso inicia la versión nueva cuando lo abrís. Si la instalación se interrumpe, completá la extracción antes de jugar. El launcher no descarga nada por su cuenta. No hace falta copiar perfiles entre PC. No abras un perfil migrado con versiones anteriores sin respaldo.
- **Respaldo local** — Con el juego cerrado, usá Windows + R y pegá `%APPDATA%\Godot\app_userdata\Edran - Godot Prototype`. Copiá la carpeta completa fuera del juego antes de la primera actualización. Los personajes están bajo `edran-character`. Conservá el nombre interno del proyecto y el mismo usuario de Windows al exportar y jugar. [Dónde guarda Godot los datos](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html).

## Conectarse

**En la misma red doméstica** — Conecten ambas PC al mismo router, con comunicación entre equipos habilitada. En el juego el anfitrión elige la IPv4 de su conexión local. Una red de invitados puede impedir la conexión.

**Desde casas distintas** — Usen una VPN privada que permita tráfico UDP entre sus equipos. Como ejemplo, los dos pueden instalar [Tailscale para Windows](https://tailscale.com/download/windows) e iniciar sesión cada uno con su cuenta. Si ya tienen conectividad por la misma red privada, pasen a la sala.

1. En [Machines](https://console.tailscale.com/admin/machines), el anfitrión selecciona únicamente su PC y usa el menú de tres puntos y Share. Envía una invitación de un solo uso en privado. Su amigo la acepta. Se requieren permisos para compartir y aceptar en cada red.
2. Compartir la PC puede permitir acceder a otros servicios de la máquina según sus permisos. Revisen los controles de acceso y limiten la comunicación entrante al juego, UDP 32151 desde el equipo invitado. No habiliten salida de Internet, subredes ni reglas generales. Pueden retirar el acceso tras la prueba. [Guía y revocación de invitaciones](https://tailscale.com/docs/features/sharing).
3. Conecten la VPN antes de abrir el menú Cooperativo. Busquen la IPv4 del anfitrión en la aplicación. Las direcciones habituales de Tailscale van desde 100.64.0.0 hasta 100.127.255.255. Verifiquen que coincida exactamente con la dirección que seleccionan en Edran.

**Dentro de Edran**

1. Abran Cooperativo · Beta y revisen que figure exactamente la misma versión en los dos equipos.
2. El anfitrión elige clase y su IPv4 de la red acordada, pulsa Alojar partida y pasa la dirección y el código de diez caracteres por privado.
3. El invitado elige clase, pega la dirección del anfitrión sin puerto y el código en los campos de Unirse a una partida, y pulsa Conectarme. La invitación de VPN y el código de Edran son dos cosas distintas.
4. Al entrar, comparen las vidas de ambos y el daño sobre un mismo enemigo. Ganan al superar la tercera oleada. Si los dos caen, pierden. Al terminar el anfitrión puede pulsar R para jugar otra vez.
5. Esc cancela la sala para los dos. Para volver a jugar, creen otra sala con un código nuevo. Otro Esc vuelve a la portada.

| Acción | Tecla |
|---|---|
| Movimiento y carrera | WASD y Shift |
| Apuntar y atacar | Ratón y clic izquierdo o F |
| Habilidades de clase | 1 y 2 |
| Esquivar y tomar poción | Espacio y Q |
| Repetir al terminar | R del anfitrión |
| Salir | Esc |

## Si no conecta

- Si solo aparece 127.0.0.1, esa opción sirve para probar con dos procesos de una misma PC. Verificá la conexión de red o VPN y volvé a entrar al menú para que lea las direcciones.
- Si no se puede alojar, cerrá la otra sala o revisá la interfaz elegida. Si se agota la espera, comprobá que ambos estén conectados a la red correcta y que el firewall permita a Edran recibir UDP 32151 desde tu amigo por esa red. Al cambiar de carpeta puede cambiar la ruta del EXE. Conservá el firewall activo.
- Si aparece “Versiones incompatibles”, vuelvan a extraer el mismo ZIP y revisen que abrieron la carpeta correcta. Si el código es incorrecto, creen otra sala.
- No usen una IP pública ni abran el router. Esta beta carece de cifrado de transporte propio, reconexión, cambio de anfitrión, emparejamiento público y servidor de retransmisión. Usen únicamente redes y compañeros de confianza.
- Para informar un problema anoten las versiones, quién alojó, red local o VPN, clases, oleada y mensaje exacto. No publiquen códigos, invitaciones de VPN, contraseñas ni direcciones personales.

## Qué probar después

1. Verificar los ZIP en dos PC Windows, primero en red local y después desde dos casas. Anotar cortes, retraso de ataques, lectura de zonas de peligro y sensaciones de las siete clases.
2. Confirmar en ambas PC que el nombre, nivel, inventario y progreso de campaña siguen iguales al terminar la sala y tras la siguiente actualización. Si un personaje desaparece, detener la prueba y revisar usuario y carpeta antes de crear un reemplazo.
3. Integrar una zona de la campaña existente con una copia temporal de cada héroe, envío validado de apariencia y transición conjunta. Antes de activar recompensas, verificar que desconexión, duplicados y reinicios no puedan duplicar botín ni sobrescribir perfiles.
4. Evaluar una distribución automática privada con manifiesto de versión, verificación del paquete, instalación en carpeta nueva y recuperación si falla. No incluir secretos de GitHub en el cliente.
