# 119C · Cambios de barra

SkillAuthority sigue validando identidad y seis ranuras mediante SkillLoadout.
La configuración instala clase, identidad y progresión al final de la validación.
Un perfil rechazado deja la autoridad nueva vacía.

- `preview_assign(slot: int, id: String, revision: int) -> Dictionary` consulta
  Loadout.assign en copia. Rechazo o revisión obsoleta devuelve {}. Si procede,
  delega en `c119_slot_change.gd::describe(slots: Array, slot: int, id: String)`.
  La respuesta tiene kind (same, swap o replace), action y hint de presentación.
  El índice interno empieza en cero. En pantalla empieza en uno.
- El panel consume la revisión mostrada. Ante rechazo refresca sin reintentar.
  Los permisos del Refugio se comprueban también al pulsar. En la barra,
  estar equipada no equivale a poder lanzarla. Se mantiene el bloqueo por nivel.
- `SkillRuntime.inspection(slot: int)` rechaza índices fuera de 0–5 o falta de
  actor/autoridad con allowed=false y reason=invalid antes de indexar la barra.

El panel no almacena temporizadores ni copias persistentes del equipamiento.
No se cambian esquema, enfriamientos, coste, recarga o básico independiente.
