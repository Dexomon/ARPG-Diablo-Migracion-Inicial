# GODOT-002B-CORE · Loot 2.0 007D.1

Rama feat/godot-002b-core, base f6ef3c8 (#31). Contrato leído en 00e4fe0 (#33). El inventario y drops provisionales de #32, habilidades de #33 y misiones de #34 siguen en su cadena independiente. El adaptador futuro de ChatGPT podrá precargar exclusivamente `res://loot/api.gd`.

| Método estático | Contrato |
|---|---|
| generate(context: Dictionary, seed: int, ordinal: int = 0) → Dictionary | Pieza nueva o {} ante dominio inválido. Semilla y ordinal uint32. El ID identifica encuentro, premio y ordinal; cambiar sólo la semilla conserva el ID. |
| verify_generated(item: Dictionary) → bool | Recalcula desde origin y compara todos los campos, tipos, listas y cantidades. Sólo valida generación inicial. |
| can_equip(item: Dictionary, character_class: String, level: int) → bool | Valida pieza, clase habilitada por la base y nivel 1–70 suficiente. |
| base_catalog() → Array[Dictionary] | Copia profunda de 11 armas y seis bases universales. |
| rarity_probabilities(context: Dictionary) → Dictionary | Seis probabilidades normalizadas después de interpolar y aplicar requisitos. Devuelve {} para contexto inválido. |

Contexto obligatorio: encounterId, rewardId (texto no vacío tras trim JS, hasta 128 unidades UTF-16), source, encounterLevel, difficultyIndex, cls, playerLevel. unlockedTorment y highestRift tienen valor predeterminado cero. El generador captura únicamente estos campos del emisor. Los argumentos JSON de semilla, ordinal y nivel deben verificarse como enteros antes de llamar a firmas tipadas, para evitar truncamientos del lenguaje. Los orígenes importados sí se comprueban antes de convertir.

FNV-1a sobre unidades UTF-16 de la tupla JSON, seguido de Mulberry32 en aritmética uint32. El orden de los sorteos, incluidos los de una sola opción, importa. Las tablas mantienen orden de catálogo y de afijos. Se reutilizan la curva de iLvl, el presupuesto por pieza y los atributos de clase de #31. Las pruebas distinguen el daño de arma histórico del DPS base calibrado, que aparecen en campos separados del original.

**Diferencia de esquema detectada.** El JS calcula allocation al generar affixes pero omite el mapa del objeto devuelto. El contrato público de #33 lo exige. La pieza Godot incluye el mapa stat → points y el oráculo lo reconstruye exclusivamente desde los afijos JS. Para importar una pieza JS recién generada, el adaptador deberá materializar este campo y validar el conjunto. Para pasarla al verificador JS estricto, retirar sólo ese campo de la copia. El inventario godot-demo-1 necesita su propio adaptador. La autoridad sobre el contexto, unicidad de entrega y estado del inventario corresponde al gameplay.

**Precisión.** El lector JSON de Godot puede redondear el último decimal incluso con full_precision. El verificador acepta la pieza regenerada exacta o su representación canónica pasada por JSON Godot a precisión completa. Para guardar un objeto usar JSON.stringify(item, "", false, true). No redondear para presentación antes de validar. En pruebas se compara además cada campo numérico con el oráculo JS (enteros exactos, fracciones con tolerancia relativa 1e-13). No se concede esa tolerancia al validador.

## Reproducción desde la raíz

```sh
node godot-prototype/tests/loot/oracle.mjs > /tmp/edran-loot.jsonl
godot --headless --path godot-prototype --script tests/loot/parity.gd -- /tmp/edran-loot.jsonl
godot --headless --path godot-prototype --script tests/balance/parity.gd
godot --headless --editor --path godot-prototype --import --quit
godot --headless --path godot-prototype --fixed-fps 60 --script tests/smoke.gd
node --test --test-isolation=none tests/*/*.test.mjs
```

Node 24.22.3 y Godot 4.7.2 headless. 1.377 piezas, cero fallos. La matriz incluye siete clases, 24 dificultades, ocho fuentes, 17 bases, cinco rarezas base, tres calidades, cero a tres engarces, puertas de nivel y fisura, campaña con valores por defecto, semillas y ordinales extremos. Unicode se prueba en los identificadores que alimentan el hash, incluidas parejas sustitutas válidas, acentos combinados, controles y límite de longitud. La semilla pública es numérica. Se verificaron las 1.377 piezas JS normalizadas, las 1.377 relecturas de JSON Godot y el rechazo de campos ausentes, contadores fraccionarios y afijos adulterados. Balance: 1.406 comparaciones, cero discrepancias. Arena de #31 sin activos opcionales: 21/21. Suite JS: 163/163.

El importador del editor registró un aviso de escucha de servidor local restringida en el entorno. Los scripts headless se ejecutaron. No se midieron FPS ni se ejecutaron escenas de las ramas paralelas. La siguiente comprobación corresponde al adaptador inventario/premios y a su idempotencia; gemas, economía, fabricación, poderes, sets y Cubo quedan para sus propias entregas.
