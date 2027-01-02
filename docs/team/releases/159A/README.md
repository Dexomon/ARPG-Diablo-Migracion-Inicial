# Amigos · Prueba con cuatro procesos · GODOT-159A.1

Fuente [#614](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/614), commit `bf26b01d02cb06e765bf5f64b1e347fb2da45f1f`. [Validación y publicación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53316483037). La rama para jugar sigue siendo **play/godot**. Estos instrumentos de coordinación son solo para QA.

## Repetición

Con Python 3, Godot 4.7.2 y una copia descartable del proyecto ya importado desde la distribución, desde la raíz de coordination/edran:

```bash
python3 -B docs/team/releases/159A/four.py /ruta/al/proyecto --godot godot
```

La prueba inicia cuatro procesos simultáneos en dos tandas. Cada proceso abre una partida de prueba en una carpeta temporal. Solo utiliza 127.0.0.1, un puerto UDP efímero y una invitación temporal que no imprime. El directorio temporal coordina los momentos del corte y los objetivos de prueba. Los paquetes de juego van por ENet. Los ataques letales del anfitrión y el descubrimiento de la piedra son inyectados por el guion. La visita, la sincronización, los guardados y la reconexión usan el juego. No ejecutar sobre perfiles reales.

## Resultado local de A + C

Linux, Godot 4.7.2 sin pantalla, distribución ensamblada para 159A.1. Dos tandas completas, sin errores en la ejecución final. Cada proceso vio tres aliados en el mapa f0 de semilla 345.

| Grupo | Anfitrión | Invitado con corte | Otros invitados | XP durante el corte en ese orden | XP tras reconectar |
|---|---|---|---|---|---|
| 1 | Guerrero | Cazador | Arcanista, Paladín | 10 / 0 / 10 / 10 | 10,2 / 10 / 10,2 / 10,2 |
| 2 | Asesino | Nigromante | Monje, Guerrero | 10 / 0 / 10 / 10 | 10 / 10 / 10,2 / 10,2 |

- Los ocho procesos registraron dos bajas cada uno. Repetir la segunda baja no otorgó más XP. La bonificación de racha es local y temporal. La prueba exige XP positiva en la baja compartida, sin presuponer rachas idénticas.
- Los seis invitados recibieron f0 durante la visita y recuperaron el diario inicial y sus piedras propias al salir. Una versión preliminar de la prueba comparaba el diccionario JSON directamente con el estado en memoria y falló. La versión final exige que el lector real de campaña acepte el guardado y reconstruya el estado exacto capturado **antes** de viajar.
- Prueba adicional de historial en un proceso, con [el guion de A](../../backlog/2026-12-31/ANTIGRAVITY_156A/pruebas/history_four_158a.gd). Los tres invitados recibieron 8.192 bajas al entrar y alcanzaron 16.384 tras el corte simultáneo. Los tres retiraron las 8.192 bajas nuevas sin premios retroactivos.
- La suite `tests/coop/travel_159ac.gd` de la distribución reprodujo y luego validó las correcciones de actualización de mapa abierto, separación de interiores por acto y recuperación del diario durante una transición con tres jugadores.

Falta validar entre equipos físicos con Windows, firewall, latencia y pérdida de paquetes de una LAN o VPN privada, además de mando, legibilidad y rendimiento gráfico. Todos los participantes deben actualizar la misma rama y comprobar en Esc → Amigos que tienen la misma versión.
