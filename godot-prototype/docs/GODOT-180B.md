# GODOT-180B · Activación física y revisita de grupos densos

Rama B sobre d625f348d159e12219204987bb08efefdf7a4456. Referencia de ensayo 0afd0b3ac3f1a2a9fbb5b302dbce39f2ae117315. Copiar scripts/world_v2/dense_pack_physical_regression/ y tests/world_v2/dense_pack_physical_regression/ a godot-prototype/ de una copia aislada de la referencia. Añadir balance/ y loot/ de la distribución 203b22873dda611e6dd1ccb366dffff02031c33b, ausentes en la fuente. La primera prueba sin esos módulos no creó la población.
Desde godot-prototype/ tras importar el proyecto con Godot 4.7.2 en Linux, ejecutar

    godot --headless --path . --script tests/world_v2/dense_pack_physical_regression/smoke.gd

En Arena f0, semilla 713, cuatro ticks manuales redujeron pendientes de 2087 a 1997. De 183 nodos vivos, 131 estaban dormidos. En combat_preview V2 se siguieron cuatro grupos, 50 miembros al entrar y 49 al volver por hub/act-0. Espera máxima de un tick en ambos sentidos, cero ausencias en seis ticks, presupuesto 32, identidad y estado del herido conservados. Ver observed.txt. No se reprodujo inanición en este caso, por lo que la prioridad alternativa queda como propuesta. Los ticks manuales no miden tiempo de render ni FPS. 176B amplía los casos mixtos.

[Contrato y consumo](../contracts/GODOT-180B.md). Candidato para revisión de A, sin publicación en play/godot.
