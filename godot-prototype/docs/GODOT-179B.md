# GODOT-179B · Cobertura caminable por puerta y alternativas

Rama B sobre 4a8202efd5b3eb2b876369cba10d4c4f274a9db8. Referencia de ensayo 0afd0b3ac3f1a2a9fbb5b302dbce39f2ae117315. Copiar scripts/world_v2/route_encounter_coverage/ y tests/world_v2/route_encounter_coverage/ a godot-prototype/ de una copia aislada de la referencia.
Desde godot-prototype/ tras importar el proyecto con Godot 4.7.2 en Linux, ejecutar

    godot --headless --path . --script tests/world_v2/route_encounter_coverage/smoke.gd

Godot headless completó 210 casos y 1140 recorridos en 40 s. Semillas 0, 7 y 42 en 35 regiones. En dificultad 0, cobertura principal 4714/8375 y alternativa 4626/8335, 282 huecos y 65 propuestas. En dificultad 3, 5506/8375 y 5417/8335, 224 huecos y 20 propuestas. Se cuentan tramos por recorrido, que pueden superponerse. Ejemplo sin espacio legal en f0, semilla 0, dificultad 0, gate-v2/f0>f1 entre (30,16) y (48,16). Se comprobaron reservas, suelo, identidad del layout y repetibilidad. Sin verificación de cámara.

[Contrato y consumo](../contracts/GODOT-179B.md). Candidato para revisión de A, sin publicación en play/godot.
