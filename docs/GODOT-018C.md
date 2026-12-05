# GODOT-018C · inspección

| Calle de cálculo | Legado js/main.js | Fuente usada en Godot |
|---|---|---|
| Atributos y vida | calc:74 agrega P, equipo y estadísticas | Stats.evaluate effective, raw cuando se expone |
| Crítico, AS, CDR, coste | porcentajes y caps de BAL, soft caps ca7 y compresión ca8 | fracciones de Balance 2.0 character.mjs, mitigación de encounters.mjs |
| DPS, área, procs | ca9/ca10 incorporan buffs y estimaciones | Stats no exporta derived; no reconstruir DPS |
| Sets, gemas, joyas, estrellas | ca4, ca31, ca34, ca40 inyectan fuentes virtuales | equipment_stats.contributions ya incluye afijos modificados y fuentes verificadas |
| Renacer, títulos y otros | ca39 y ca43: multiplicadores posteriores al cálculo; ca30/32/33/37/38/42 añaden poderes contextuales | sin equivalencia automática |
| Curación, recurso y movimiento | P.regen/lph/ms, EF y actor C | healPerProc de gem_bridge sólo es potencial; recurso/estado dependen del actor |

El catálogo enumera todas las claves reales de effective de JS. El modo reference_ungeared sólo expone el subconjunto de reference_data.COLUMNS. Los datos de nivel y XP provienen de progression.snapshot. Efectos de élites, elementos, hallazgos y vida por golpe siguen sin un valor consolidado en esta vista.

Desde godot-prototype: node tests/stat_inspection_core/oracle.mjs y godot --headless -s tests/stat_inspection_core/test.gd. Siete clases, claves JS exactas, valores del modo referencia, incrementos, ausencias, entradas inválidas y fuentes repetidas; cero fallos. No se evaluó la interfaz ni se montaron ramas externas.
