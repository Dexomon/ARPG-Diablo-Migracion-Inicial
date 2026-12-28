# 121C · Contexto de habilidades

El panel usa `c120_skill_card.describe(plan, stats, kind_label, level = 0)`.
El nivel se lee de SkillAuthority. Al omitirlo se mantiene la consulta de
120C sin proyección de poder. La función agrega el resultado de
`c121_context.lines(plan: Dictionary, level: int) -> PackedStringArray`.

Solo se admiten planes producidos por ExecutionSpec. Los efectos especiales
con factor lineal conocido muestran su coeficiente por impacto, usando
SkillRuntime.level_power con la expresión que ya utilizaba el combate.
El valor es previo a críticos y mejoras temporales. No se estima daño en
situaciones dependientes de recursos, cantidad de blancos o colisiones.
Sin señales, mutación de estadísticas ni persistencia. Las constantes de
meteorito, aliado, salto de fase y ancho de rayo son las del ejecutor.
