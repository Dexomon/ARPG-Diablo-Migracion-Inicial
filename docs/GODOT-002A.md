# GODOT-002A · Paridad del núcleo de Balance 2.0

Base e702b0c del PR #30. Los seis módulos en `godot-prototype/balance` son funciones estáticas sobre valores. La arena conserva su propio combate, salud entera y recompensas de prototipo. La conversión futura entre daño fraccionario y vida entera necesita una decisión explícita.

| Autoridad JavaScript | Puerto y contrato |
|---|---|
| core.mjs | curves.gd conserva niveles 1–70, XP por ascenso hasta 69, índices 0–23, presupuestos defensivo y ofensivo iLvl 1–130 y cuatro asíntotas Paragon. XP requerida se redondea al entero más cercano. XP por encuentro conserva fracciones. |
| encounters.mjs | combat.gd calcula impacto, crítico, esperanza y DPS multiimpacto. La defensa mitiga cada componente por separado, aplica reducción, bloqueo y escudo por evento. La esquiva pondera la pérdida esperada. encounter.gd genera siete arquetipos, aplica penalización de nivel y calcula TTK en segundos con DPS positivo. |
| character.mjs y calibration.mjs | character.gd aplica atributos de siete clases, fuentes identificadas, topes y las cuatro ramas Paragon calibradas. Entradas de modificadores en unidades finales, porcentajes en fracciones. rotation.gd usa el generador y consumidor sintéticos, recursos, disponibilidad y recarga para obtener DPS por rotación. |
| equipment.mjs y calibration.mjs | power.gd separa puntos por ranura y rareza de la base de arma y armadura. Usa ancla calibrada 0,50 y divide daño de arma por APS. El control histórico usa 0,20; audit.mjs expone además una alternativa 0,55 a nivel 70. No se selecciona esa alternativa para juego. |

Las APIs rechazan dominios inválidos devolviendo diccionario vacío o NaN según el tipo de salida. Los contadores aceptan sólo enteros seguros de JavaScript. El importador futuro deberá validar primero ranuras, identidad de piezas, presupuesto gastado y procedencia de cada afijo. El evaluador actual trabaja con aportes explícitos, sin importar personajes ni procesar inventarios. Faltan el desglose completo de procedencia de salida, atributos innatos personalizados y variantes configurables de calibración para reproducir toda la API JS. Loot, fabricación/economía, gemas, poderes, sets y Cubo deberán producir aportes validados antes de agregarlos; el Atlas requerirá su propio adaptador. Mantener una sola autoridad por fuente.

## Ejecución desde la raíz

```sh
node godot-prototype/tests/balance/generate.mjs
git diff --exit-code -- godot-prototype/tests/balance/oracle.jsonl
godot --headless --path godot-prototype --script tests/balance/parity.gd
godot --headless --path godot-prototype --script tests/balance/report.gd
godot --headless --path godot-prototype --editor --import --quit
godot --headless --path godot-prototype --fixed-fps 60 --script tests/smoke.gd
node --test --test-isolation=none tests/*/*.test.mjs
```

Node 24.22.3 y Godot 4.7.2 headless. 1.406 comparaciones con el oráculo JS, cero discrepancias. Incluyen todos los niveles, dificultades y presupuestos, siete arquetipos, siete clases, cuatro rotaciones y Paragon hasta 9007199254740991. XP requerida se compara exactamente; otros valores numéricos admiten error absoluto de 1e-12 por el mayor entre uno y el valor esperado. Comprobaciones adicionales de rechazo de dominio. Regresión JS 163/163; arena sin recursos opcionales 21/21. El informe CSV evalúa 36 encuentros con un guerrero y sólo un arma de referencia, incluyendo condiciones extremas. Son estimaciones del modelo. Falta validación jugable antes de integrar.
