# GODOT-159A.1 · Amigos y navegación

La distribución jugable para PC se actualiza en `play/godot` mediante GitHub Desktop. Cerrá Godot y respaldá los perfiles antes del pull. Usá el proyecto habitual de la raíz. Tras abrir con F5, todos deben ver GODOT-159A.1 en Esc → Amigos.

En una LAN o VPN privada de confianza, el anfitrión elige la IPv4 de esa red, abre su mundo y copia la invitación. Cada invitado abre su personaje, entra a Amigos y pega la invitación en IPv4. Hay cuatro plazas en total. 127.0.0.1 es solo para la misma máquina. Revisá el permiso de red privada de Godot y UDP 32151 si no hay contacto. No exponer el puerto públicamente.

## Integración de 136C y Amigos

- El Códice B enlaza hábitats y fichas con visor animado. El atlas de tránsito muestra la ubicación y los caminos conocidos. Se integran #611, #612 y #613 sobre #610.
- Antes, dos herrerías de actos distintos compartían la misma sala. La clave de cada interior incluye el acto y el grupo muestra nombres locales de los destinos.
- Cuando el anfitrión transmite un cambio de piedras o poblados se actualizan ambas pestañas abiertas del invitado. Conservan la selección y caducan las solicitudes anteriores. Una baja sin cambios de destinos no invalida el viaje.
- Si una tercera conexión sigue activa y el anfitrión está en transición, un invitado que reconecta recibe el diario público aunque la sala no acepte nuevas visitas. Las reglas de ingreso, recompensas y guardado individual se conservan.

## Reproducción y límites

En una copia de la distribución con los cambios, perfiles descartables y Godot 4.7.2 en Linux, el nuevo caso falló en seis verificaciones antes de corregir las salas y el mapa. Con una tercera conexión falló también la recuperación del diario. Pasaron los ocho scripts de cooperativo tras las correcciones, incluido el caso nuevo. Desde el proyecto importado, en Bash:

```sh
for t in tests/coop/*.gd; do godot --headless --path . --script "res://$t" || exit 1; done
```

El caso travel_159ac utiliza dos partidas y una tercera conexión de transporte. Simula activaciones, cambio de acto y transición en memoria, con tráfico de red local. Verificar en dos o más PC físicas la entrada y salida desde la portada, la posición en el mismo interior y en actos distintos, el cambio de piedras con G abierto, reconexión durante una transición y el regreso al perfil propio. Pendientes red física, latencia variable, mando y revisión visual en Windows.
