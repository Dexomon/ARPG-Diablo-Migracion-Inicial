# GODOT-109B · Conservación de vivos, derrotados y pendientes

`population.gd.capture(projection,live,dead,pending,validate)` requiere la proyección exacta del adaptador V2 de A y una partición completa de sus miembros. `restore(projection,snapshot,confirmed_dead,validate)` contrasta contexto y bajas confirmadas. A suministra `validate.call(member,state)` para verificar cada actor y conserva la autoridad sobre perfil, posición, salud y fases. Sólo en memoria.
