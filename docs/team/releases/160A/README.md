# GODOT-160A.1 · Plazas, invitaciones y salida

Fuente [#615](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/615), commit `97228b39c16385119b04a85096904e03a84ccede` sobre #614. [Validación y publicación de play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53321089931). El jugador solo necesita actualizar la rama habitual.

## Evidencia de A y C en Linux

- En 159A.1, cancelar la conexión después de la admisión y antes de procesar la bienvenida dejaba una reserva de 25 segundos. También se reproducía el aviso genérico para un código incorrecto y para un anfitrión ocupado. En desarrollo se detectó que ocultar el menú borraba el campo de la sala activa. Se corrigió y se probó otra vez.
- Los diez scripts de cooperativo pasaron en Godot 4.7.2 sin pantalla. Las 46 comprobaciones de `tests/coop/invitation_160a.gd` cubren admisión y reconexión. Las 31 de `tests/coop/lobby_160a.gd` comprueban los controles, la visibilidad del código, la selección con teclado, los campos inválidos y el ancho de controles en tres resoluciones.
- Probado el paquete ensamblado con el guion adjunto y un personaje descartable en Amigos con tres conexiones locales. La conexión interrumpida reservó una plaza, la incorporación de reemplazo fue rechazada durante la reserva y la interfaz indicó una plaza libre 25.182 ms después de observar la reserva. El reemplazo ingresó y las tres salidas voluntarias dejaron tres plazas libres. Reloj real sin adelantar los tiempos de ENet.
- Pasó el guion de cuatro procesos de 159A con las siete clases. Dos grupos completos en f0, un corte por grupo y seis diarios de invitados reconstruidos con sus descubrimientos privados. Cada jugador conectado ganó 10 XP durante la primera baja, el desconectado ganó 0. Tras reconectar, todos ganaron entre 10 y 10,2 XP por una segunda baja. Repetir el aviso no incrementó los premios.

## Repetir en una copia descartable

Desde la raíz de coordination/edran, con el proyecto de play/godot ya importado en otra carpeta. Las pruebas usan solo 127.0.0.1.

```sh
godot --headless --path /ruta/al/proyecto --script "$PWD/docs/team/releases/160A/reservation.gd"
python3 -B docs/team/releases/159A/four.py /ruta/al/proyecto
```

Queda pendiente el portapapeles de Windows, selección de adaptador físico, mando y una visita desde otro equipo en red privada. El control de plazas no cifra el tráfico ni abre puertos externos. No guardar códigos de invitación, perfiles reales ni capturas con datos de conexión en el repositorio.
