# 112C · Puntería y barrido

C mantiene `scripts/integration_c/c112_trajectory.gd`. El consumidor
`scripts/integration/skill_runtime.gd::_tick_slice` entrega el espacio físico,
los extremos globales del paso, el modo de perforación y una lista de exclusión
por proyectil a la función estática

```gdscript
sweep(space: PhysicsDirectSpaceState3D, start: Vector3, finish: Vector3,
    piercing: bool, excluded: Array[RID]) -> Array[Dictionary]
```

Requiere un mundo activo y posiciones finitas. Devuelve impactos intersect_ray
ordenados de cerca a lejos, hasta la primera barrera inclusive. Segmento nulo o
libre devuelve una lista vacía. Capas 1 y 4. Si el origen está dentro de un
cuerpo también lo detecta. En modo perforante añade a excluded los RID de los
enemigos vivos atravesados. Cada repetición excluye un cuerpo adicional o termina.
La consulta no aplica daño ni guarda referencias para otro paso. Un impacto
terminal conserva su posición. El adaptador sigue siendo autoridad de daño y FX.
Las exclusiones desaparecen con el vuelo al caducar o al limpiar el mapa.

`scripts/player.gd` captura _attack_has_point con el rumbo y la selección al
iniciar el básico. Un punto explícito sin ID mantiene la dirección al soltar.
Con ID se conserva el seguimiento de ese actor si sigue siendo elegible.
Sin punto se conserva la asistencia previa. El contacto efectivo del básico
sigue a cargo de BasicFlights, incluidos strike(0), el texto Fallo y la
cancelación sin recibo. Estado transitorio, sin cambio de esquema.
