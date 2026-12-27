# 111C · Observación de contactos

C mantiene `scripts/integration_c/c111_contacts.gd`. Instanciar una sonda por ciclo.
Después del paso físico, llamar una vez por enemigo a
`observe(actor: CharacterBody3D, lift: float, warning_visible: bool) -> void`.
Se requiere un cuerpo vivo en el árbol que haya ejecutado move_and_slide.
El segundo dato es la Y local de visual y el tercero es telegraph.visible.
`report() -> Dictionary` entrega contadores enteros de muestras, fotogramas por
actor con aviso y entradas de colisión estática o entre enemigos. No deduplica
contactos persistentes. maxBodyError, maxLift y maxVy son máximos absolutos
en metros, metros y m/s. No lee diagnósticos del motor.

`crosses(a: Vector3, b: Vector3, solid: Rect2) -> bool` recibe centros consecutivos
y una caja XZ de tamaño positivo, todos en el mismo marco. Cuenta interior,
incluso al saltar de lado en un paso. Excluye tangentes. No mide penetración
parcial del radio, mallas rotadas ni teletransportes. La sonda es RefCounted,
sin referencias retenidas al actor, sin señales ni persistencia. Solo la consume
`tests/integration_qa_v2/c111_crowd.gd`. El lector Python rechaza registros
incompletos, ciclos repetidos, errores y avisos de motor.
