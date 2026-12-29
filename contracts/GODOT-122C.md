# 122C · Lectura táctil del grimorio

`c122_rune_reader.compare(id: String, selected: int, level: int, stats: Dictionary)
-> String` compone la opción base y cinco runas desde el catálogo. selected es
-1 o el índice de la runa equipada. stats contiene las estadísticas efectivas.
SkillRules calcula los términos sin autorizar el lanzamiento. Un ID desconocido
devuelve texto vacío. No recibe el perfil, callbacks de edición ni monedas.

`c122_field_notes.lines(plan: Dictionary) -> PackedStringArray` usa únicamente
planes de ExecutionSpec y constantes del motor. Distingue el tiempo de la
mejora personal y el de los aliados. El recuento es de invocaciones solicitadas
por el plan, condicionado por el límite de aliados del combate.

SkillPanel es el único consumidor de la comparación. En modo lectura oculta
las acciones de runa, rechaza equipar y permite navegar por la lista. Al abrir
de nuevo muestra la ficha. El texto se reemplaza al cambiar de selección.
No se persisten controles ni consultas.
