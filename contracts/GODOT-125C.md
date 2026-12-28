# GODOT-125C · Contrato del banco de builds

C mantiene `scripts/integration_c/c125_build_bench.gd`. A valida el montaje. El consumidor es `tests/integration_qa_v2/c125_builds.gd`. El banco es un RefCounted por ejecución, sin señales, escenas, guardados ni inventario compartido. Descartar la referencia libera el banco. No hay recompensas canjeables.

## API

* `enable() -> bool` comprueba los puentes de Loot, equipamiento y combate. Carga los módulos de Balance del ensamblado y su tabla MAIN. Sin dependencias devuelve false. La rama fuente sola no contiene el ensamblado.
* `sample(cls: String, level: Variant) -> Dictionary` requiere enable, un ID de ClassCatalog y un entero 10, 35 o 70. El ID de Balance es paladín con tilde, el catálogo de habilidades normaliza a paladin. Si falla la selección de equipo, autoridad de barra, cotización, métrica o dominio, devuelve un diccionario vacío. No sustituirlo por ceros.
* `matrix() -> Array[Dictionary]` devuelve 21 filas ordenadas por nivel y clase. Falla como conjunto vacío si falta una fila.
* `differences(baseline: Dictionary, candidate: Dictionary) -> Dictionary` opera sobre métricas con idénticas claves y números finitos no negativos. Devuelve candidato menos base sin redondeos. Rechaza tipos mixtos no numéricos, claves faltantes y desbordamientos con un diccionario vacío. El consumidor debe emparejar contextos iguales.

## Fila

`cls, level, main, resource, skillId, skill, runeIndex, rune` identifican personaje, atributo principal, recurso y habilidad. `ordinals` contiene un entero por ranura, `spareOrdinal` identifica el segundo arma. `weapon` y `spare` son IDs de base, no de instancia. La instancia depende de la procedencia completa. Las dos armas pueden tener la misma base y tiradas distintas.

`before`, `after` y `delta` contienen 37 escalares cada uno. Incluyen los 24 campos efectivos de Character, entre ellos health sin redondear, armor y resistance como índices y physicalMitigation y elementalMitigation como fracciones. Los otros 13 son los siguientes.

| Campo | Unidad y autoridad |
|---|---|
| dps, ttk | Daño básico esperado por segundo y segundos para un élite, CombatBridge.attack_profile y Encounter.ttk |
| physicalEhp, elementalEhp | Vida efectiva por separado, Combat.defense |
| physicalLoss, elementalLoss | Pérdida media por golpe puro de cada canal contra la misma amenaza |
| coefficient, normalHit, criticalHit | Coeficiente y daño entero por un contacto sin otros efectos, ExecutionSpec y CombatBridge.outgoing_coefficient |
| cost, cooldownSeconds | Puntos por uso y recarga en segundos, SkillRules.quote_cast |
| resourceLeft, recovery1s | Saldo inmediato y saldo un segundo después, controlador de recursos sin gastos adicionales |

Los datos de prueba se calculan localmente. La matriz GDScript no lee el oráculo. Sólo el test de paridad abre el archivo de referencia. No importar estos objetos al inventario ni aplicar sus valores a actores.
