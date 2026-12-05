# Frontera Atlas · matriz reproducida

| Caso | JS | Godot congelado | Adaptador |
|---|---|---|---|
| Recibo sin respaldo, revisión incorrecta, clase ajena | rechaza | rechaza | rechaza |
| jewels explícito null | acepta | rechaza | rechaza |
| Revisión esperada explícita null | rechaza | acepta | rechaza |
| Retirar maestría con clave numérica | acepta | rechaza | rechaza |
| Coma final | rechaza | acepta | rechaza |
| Clave JSON duplicada | acepta | acepta | rechaza |

Aceptar revisión nula confunde omisión con desactivación del control. La eliminación con clave numérica puede ocultar una operación mal formada. JS tolera autoridad sin joyas declaradas como null, pero para el adaptador la omisión y null son distintos. La identidad y el respaldo se verifican en el núcleo. Para un port futuro se propone distinguir argumento omitido, validar tipo antes de despachar y especificar el formato de importación; conservar perfil previo ante rechazo.

Desde godot-prototype: node tests/passive_qa/boundaries.mjs > /tmp/atlas035.jsonl. Ejecutar godot --headless -s tests/passive_qa/boundaries.gd -- /tmp/atlas035.jsonl y repetir con tests/atlas_boundary_core/test.gd. Ocho sondas comparadas, cuatro divergencias históricas reproducidas; 121 intentos con siete patrones de tipo inválido, control de tamaño y roundtrip canónico, cero fallos. No se ensayó migración de un perfil personal.
