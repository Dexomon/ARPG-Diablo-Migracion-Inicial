# Encargo para Codex — GODOT-002D · Economía, fabricación y mejora
Repositorio Dexomon/ARPG-Diablo-Migracion-Inicial. Partir exactamente de #37, commit `6aea1b3b7cba9883e75a3086ad030ead64350f79`, rama `feat/godot-002c-gems-workshop`. Crear `feat/godot-002d-economy-workshop`. No merge. Revisar AGENTS.md y el PR #37. Leer `godot-prototype/contracts/PARALLEL_API.md` desde la rama de ChatGPT `feat/godot-002b-gameplay-integration` sin fusionarla. Mantener las APIs #31/#35/#37. ChatGPT posee las escenas y adaptadores, no la matemática. Codex posee `loot/`, `balance/` si estrictamente necesario, `tests/loot/`, `docs/codex/`. No tocar `scripts/`, contratos, ensamblador o escenas.

## Oráculo y alcance
`js/balance-v2/economy.mjs`, `equipment.mjs`, `loot.mjs`, `gems.mjs`, `calibration.mjs`, `tests/balance-v2/economy.test.mjs`, `docs/ARPG-007F.md`. Portar 007F.1: ingresos, stock/materiales, desmantelar, fabricar por ranura, estrellas, enchant, reforge, historial y recibos. No inventar moneda, tasa ni receta nueva. Poderes/sets/Cubo después. Funciones puras y copias profundas; no guardar ni llamar UI.

## Fachada propuesta
`res://loot/economy_api.gd` métodos estáticos. Si otra firma mejora paridad, mantener fachada compatible o documentar diferencia antes de que el consumidor la use.
```gdscript
create_economy(stock: Dictionary = {}) -> Dictionary
materialize(item: Dictionary, history: Array = []) -> Dictionary
history_for(economy: Dictionary, item_id: String) -> Array
verify_economy(input: Dictionary, shop: Dictionary) -> Dictionary
forget(economy: Dictionary, item_id: String) -> Dictionary
salvage_quote(item: Dictionary) -> Dictionary
income_quote(context: Dictionary) -> Dictionary
economy_quote(economy: Dictionary, shop: Dictionary, command: Dictionary, context: Dictionary = {}) -> Dictionary
economy_transact(request: Dictionary, command: Dictionary) -> Dictionary
contribution_patch(item: Dictionary, history: Array = []) -> Dictionary
```
Para diccionario inválido devolver {}; history_for devuelve [] si no hay operaciones, y verificar economía antes de consultarlo. `contribution_patch` es interfaz adicional para ChatGPT: no sustituir el objeto original ni llamar dos veces a Balance. Validar el envoltorio 007E y reconstruir el resultado desde historial. No exponer piezas materializadas como piezas generadas Loot.

## Campos exactos y tipos
| Estructura | Campos |
|---|---|
| Economy | version:String "2.0-007F.1", stock:Stock, history:Array[History], receipts:Array[String], claims:Array[String] |
| Stock | metal:int, essence:int, shards:int. No negativos, JS safe, ausente/nulo 0 conforme oráculo. Gold/dust/catalizadores permanecen en shop.wallet |
| History | itemId:String (ID canónico completo de Loot, **no acortar ni limitarlo arbitrariamente a 128**), ops:Array[UpgradeOp] máximo 100 |
| UpgradeOp | type:String star/enchant/reforge; star sin otros campos; enchant index:int base cero, stat:String; reforge seed:int uint32 |
| Materialized | stars:int 0–5, locked:int o null, rolls:Array[{stat:String,roll:float,maxPoints:float,points:float}], piece:Dictionary derivado 007C |
| Materialized.piece | slot:String, ilvl:int, rarity:String, id:String, budget:float, spent:float, affixes:Array de {id,stat,points,value,category,source}, weapon:float histórico. No es pieza 007D.1 |
| Request | shop:Workshop de #37, economy:Economy, equipped:Array[String] IDs de piezas (default []), context:LootContext de #35 cuando corresponda, capacity:int 1–10000 (default 120 para modelo; gameplay decide) |
| Quote | {cost:Dictionary moneda→int} o {gain:Dictionary moneda→int} |
| Result | shop:Workshop, economy:Economy, cost o gain conforme quote |
| Patch | originalId:String, replaceAffixIds:Array[String] (IDs originales), affixes:Array de contribuciones reconstruidas (id/category/source/stat/value + points), starContributions:Array de contribuciones (id/category/source/stat/value) |

`command.id` y `claimId` son String válidos de hasta 128 unidades UTF-16, únicos en recibos/reclamos económicos; un itemId se compara con ID de pieza completo. Todos los números enteros de JSON se validan antes de convertir. Semillas/ordinal uint32. Modificadores en unidades finales, porcentajes fraccionarios. Las estrellas no cambian sockets ni original; el bono es `id="estrella/"+original.id`, category="estrella", source=original.id, arma skillDamage 0.005 por estrella, joyería additive 0.005, armadura healthPct 0.01.

## Comandos
Todos llevan id:String y type:String:
- income: claimId:String, contexto de autoridad en request.context.
- salvage: itemId:String; no equipado ni con gemas engarzadas; retira historial de esa pieza.
- fabricate: slot:String, seed:int; contexto validado, máximo 512 candidatos, rewardId craft/id, source alijo. No elegir pieza incompatible de clase.
- star: itemId:String.
- enchant: itemId:String, index:int, stat:String (un único índice bloqueado por pieza).
- reforge: itemId:String, seed:int (preserva afijo bloqueado).
Aplicar cada débito/crédito sólo en copia validada, devolver shop y economy juntos para una confirmación futura. No generar ingresos desde animaciones. No confundir recibos idempotentes de snapshot con seguridad de persistencia. Un estado viejo no es autoridad.

## Paridad y entrega
Probar todos los casos contra JS, incluidas 7 clases, 24 dificultades, materiales, cotizaciones, 5 estrellas, historial huérfano, encantamiento incompatible, reforge determinista/Unicode, transacciones duplicadas, capacidad, insuficiencia, JSON, preservación de gemas y origen, sin ganancia en ciclos de fabricación/desmantelado. Para estadísticas comparar el reemplazo de afijos + bonos contra evaluateEconomicCharacter, no sumar afijos originales y modificados. Reusar #37 contributions para gemas; conservar curación potencial por separado. Propón APIs que permitan a ChatGPT implementar la autoridad de estado/escena sin editar tus scripts. Ejecutar regresión de #31/#35/#37 y JS completo. Documentar firmas, ejemplos JSON de cada comando, diferencias, resultado real, limitaciones, siguiente lote 002E poderes/sets/Cubo (no implementarlo). Publicar PR sobre #37 sin merge.
