# ENCOUNTER_CONTENT_API — v1 (GODOT-012B)

Contrato de metadatos de criaturas y patrones candidatos. B define datos;
A conserva la autoridad de instanciación, IA, navegación, colisión,
estadísticas, progreso y recompensas. Complementa REGION_API v1; no
modifica un solo campo de Region, Layout o Spawn. No sustituye Balance.
Los tres scripts son RefCounted sin class_name, nodos, autoload, archivos,
recursos, señales ni RNG global. Toda consulta crea valores independientes.

## 1. Firmas

```gdscript
const CreatureCatalog = preload("res://scripts/encounter_core/creature_catalog.gd")
const EncounterContent = preload("res://scripts/encounter_core/encounter_content.gd")
const AttackPatterns = preload("res://scripts/encounter_core/attack_patterns.gd")
```

| Método estático | Resultado |
| --- | --- |
| CreatureCatalog.get_creature(id: String) -> Dictionary | Creature o {} |
| CreatureCatalog.list_creatures() -> Array[Dictionary] | 79 registros (74 variantes de acto, 5 jefes) |
| CreatureCatalog.list_for_zone(zone_id: String, archetype: String) -> Array[Dictionary] | Candidatas elegibles, [] si ninguna/incorrecto |
| EncounterContent.resolve(zone_id: String, spawn: Dictionary, seed: int) -> Dictionary | Content o {} |
| EncounterContent.compose(layout: Dictionary) -> Array[Dictionary] | Una Content por Spawn en el mismo orden, [] si cualquier dato inválido |
| AttackPatterns.get_pattern(id: String) -> Dictionary | Pattern o {} |
| AttackPatterns.list_patterns() -> Array[Dictionary] | 7 registros nuevos, orden de tabla abajo |

Funciones prefijadas con _ y constantes internas no son API. Los argumentos
tipados pueden sufrir coerción GDScript: el consumidor debe comprobar
los tipos de argumentos antes de llamar. Dentro de Dictionary se exigen
tipos exactos, sin coerción de float, bool, StringName.
IDs y arquetipos distinguen mayúsculas, acentos y espacios.

## 2. Creature (9 claves exactas)

| Campo | Tipo | Restricción |
| --- | --- | --- |
| id | String | ASCII, 1..40, identificador técnico estable |
| name | String | Rótulo visible provisional del prototipo |
| actIndex | int | 0..4, el de Region |
| biome | String | forest, ash, frost, citadel, abyss |
| role | String | melee, ranged, support |
| archetypes | Array[String] | No vacío, perfiles exactos de Balance intersectados con Region |
| modelKey | String | skeleton, skeleton_king, placeholder |
| patternId | String | ID de Pattern válido |
| tint | String | #RRGGBB, hexadecimal mayúsculo; sugerencia de color |

Los IDs regulares tienen forma biome-claveLegacy, p.ej. forest-goblin,
ash-archerS, abyss-lavaImp (conserva mayúsculas de la clave histórica).
Un registro describe variante regional, no individuo ni ID de acto narrativo.
actIndex/biome de la variante equivalen a los de la zona, aunque se repita
familia. La procedencia de las familias se documenta en GODOT-012B.md.
Son adversarios concretos; no se afirma que toda especie/linaje sea hostil.

Las bandas de nivel se heredan de RegionCatalog, no hay minLevel adicional
en Creature ni desbloqueos implícitos. El rol no afecta arquetipo ni cifras.
Compatible sólo con arquetipos elegibles (acentos exactos), etiquetas
técnicas light (frágil/normal/élite), stout (normal/resistente/élite) y flex
(frágil/normal/resistente/élite) intersectadas con Region. No son
multiplicadores. Todos los candidatos comparten el perfil dado por Spawn.
Cada combinación elegible regular tiene al menos dos candidatos.

### Selección por zona

- field/ruins/lair (no jefe): BIO.ros final del acto en el orden legacy.
- cave/mine: ZR.c final, spider, bat, slime, skeleton, scorp, ghoul.
- house/basement: ZR.h final, ghost, skeleton, imp, goblin, wraith, cultist.
- Zonas seguras/otras desconocidas o perfil no admitido: [].
- Cada zona lair admite exactamente una entrada para jefe, sólo en esa
  consulta: las cinco entradas de jefe tienen archetypes == ["jefe"],
  ninguna otra variante admite jefe. No se eligen como élite.
- list_creatures: actos 0..4, unión estable sin duplicados de BIO.ros,
  ZR.c, ZR.h; luego el jefe de ese acto. list_for_zone usa orden exacto
  del roster, filtrando por arquetipo, no el orden de Dictionary.
- Los cinco IDs de jefe son forest-rey-esqueleto, ash-matriarca-arana,
  frost-coloso-magma, citadel-senor-vacio, abyss-dragon-ancestral.
  Nombres de BOSSES legacy conservados, no nueva afirmación de canon
  ni BO/REG narrativos. No confundir con jefe de acto de Balance.

### Compatibilidad de modelos

| modelKey | recurso de montaje original | acción recomendada |
| --- | --- | --- |
| skeleton | res://assets/models/esqueleto.gltf (export creature:skeleton-crypt) | Usar sólo cuando existe/importó como PackedScene; si no, fallback |
| skeleton_king | res://assets/models/rey_esqueleto.gltf (export creature:rey-esqueleto) | Igual, para jefe forest |
| placeholder | Ninguno | Usar fallback local de visual.gd con ruta vacía y color tint |

La clave es semántica, no ruta. El núcleo no carga/sondea assets; composición
es idéntica con o sin modelos. Se reutiliza el esqueleto genérico para las
variantes skeleton de cinco actos, no se promete el modelo regional de
Ciudadela ni un arco/otra arma particular. Las demás familias conservan
placeholder incluso si existe una definición glTF fuente no exportada al
montaje. A puede ampliar sus aliases de presentación luego de verificar
recursos sin alterar matemáticas. No sustituir placeholder por rey
esqueleto salvo decisión explícita de presentación independiente.
tint no implica mutar material compartido; aplicar por instancia o al
fallback, no a las texturas importadas globales.

## 3. resolve y compose

resolve acepta exactamente la estructura Spawn de REGION_API:
{id:String,x:int,y:int,archetype:String,level:int}. Valida:
zone_id conocido/no seguro, seed uint32 0..4294967295, cinco claves y tipos,
ID exactamente spawn/{zone_id}/NN (dos dígitos ASCII, 00..47), x/y 1..62
(límite interior de dimensión máxima), nivel dentro de la banda de
esa región, perfil permitido, candidatos no vacíos. No toca input,
no fabrica identidad adicional ni altera el RNG global. No puede
acreditar que posición está en piso, que ordinal exista en un layout
concreto o que hay un único jefe con sólo Spawn; requiere compose para
esa validación integral.

compose primero ejecuta RegionValidator.validate(layout). Sin layout
canónico íntegro, devuelve []. Si válido, llama resolve por cada Spawn
en orden con layout.zoneId y layout.seed. No reordena/fusiona/saltea
spawns, no añade campos al Layout, no revalida estado de juego ni genera
premios; si una resolución falla, la operación entera devuelve [].

### Content (8 claves exactas)

| Campo | Tipo | Significado |
| --- | --- | --- |
| spawnId | String | Original Spawn.id, identidad local exacta |
| creatureId | String | Creature.id elegible |
| role | String | Copia de Creature.role |
| modelKey | String | Copia de Creature.modelKey |
| patternId | String | Copia de Creature.patternId |
| tint | String | Copia de Creature.tint |
| archetype | String | Original Spawn.archetype, no se modifica |
| level | int | Original Spawn.level, no se modifica |

Selección determinista: FNV-1a uint32 de bytes UTF-8 de
`decimal(seed)|spawn.id|spawn.archetype` (offset 2166136261, primo
16777619, máscara 0xffffffff tras multiplicar); luego un paso
LCG (1664525*state+1013904223)&0xffffffff; índice (state*candidates.size())>>32.
Sin reloj, hash dependiente del motor, RNG global o número de llamada.
El nivel/coords validan elegibilidad, pero no forman parte de la mezcla;
variantes conservan identidad si cambia nivel dentro de banda, mismo ID y
perfil. No se garantiza que cada seed produzca criatura distinta por
tener catálogo finito. Con compose, la semilla es la del layout; no
rebarajar al volver a una región de la misma expedición. La definición de
v1 se congela en este contrato (no se agrega clave version al output);
cambios de orden, ID o algoritmo requieren revisión versionada.

Complejidad acotada: validación/regeneración REGION_API, hasta 48 spawns,
máximo 7 candidatos regulares por roster, 1 jefe, hash de cadena acotada.
Cap y claves se comprueban antes de acceder/cotejar datos profundos; no se
copia un árbol arbitrario. compose no certifica contacto/muerte: otro layout
canónico puede ser válido, no autorizado. Usar controlador confiable.

## 4. Pattern (7 claves exactas)

id:String, shape:String (single/arc/line/circle/support),
telegraphMs:int >=400, recoveryMs:int >0,
range:float y radius:float finitos en [0,16] (unidades de mundo),
description:String no vacío. No son stats Balance ni valores
de física calibrados; A deberá consensuar escala y probar lectura real.

| id | shape | aviso (ms) | recuperación (ms) | range | radius |
| --- | --- | ---: | ---: | ---: | ---: |
| close-strike | single | 500 | 650 | 1.8 | 0.0 |
| wide-sweep | arc | 650 | 850 | 2.4 | 1.2 |
| aimed-line | line | 750 | 900 | 8.0 | 0.5 |
| ground-ring | circle | 900 | 1100 | 6.0 | 2.2 |
| support-signal | support | 850 | 1300 | 5.0 | 2.5 |
| guardian-wave | arc | 1000 | 1400 | 8.0 | 2.0 |
| guardian-ring | circle | 1200 | 1500 | 8.0 | 3.2 |

single = blanco cercano, arc = sector frontal candidato (sin ángulo fijo),
line = trayectoria señalada, circle = área alrededor de punto seleccionado,
support = señal candidata de apoyo. Las dimensiones no crean hitbox,
proyectil, invocación, buff, curación, teleport ni área de daño. El rol melee
usa single/arc, ranged usa line/circle/arc, support usa support. El patrón
del jefe se inspira en bossTick legacy, no implementa sus efectos. Cultist
support es propuesta (legacy era ranged). Rey Esqueleto support describe
intención legacy de auxiliares, no invoca ninguno. Ranged/support son
**futuros**: si A todavía no dispone de máquina de estados adecuada,
mantener la IA melee existente y sus timings reales, etiquetar fallback y
no dibujar un aviso cuya colisión no corresponda. A decide sincronización
real y aplicación de daño por una única autoridad.

## 5. Integración prevista (ejemplo, no ejecutado aquí)

```gdscript
var content := EncounterContent.compose(layout)
if content.size() != layout.spawns.size() or content.is_empty():
    return # fallar cerrado antes de instanciar
for i in range(content.size()):
    var spawn: Dictionary = layout.spawns[i]
    var data: Dictionary = content[i]
    var profile := bridge.encounter(spawn.level, layout.difficultyIndex, spawn.archetype)
    if profile.is_empty():
        return # validar todos perfiles antes de swap
    var pattern := AttackPatterns.get_pattern(data.patternId)
    # A conserva profile y spawn.id; añade data como metadata de actor.
    # Mapear modelKey en una tabla explícita de rutas verificadas; fallback si falta.
    # No sobrescribir profile con datos de criatura ni llamar recompensas aquí.
```

La implementación de A prepara los actores/perfiles/recursos completos
antes del cambio de escena, usa IDs originales en el flujo de derrotas y
recibos externos, y conserva la misma composición al revisitar un mapa
congelado. No usar creatureId como ID único de derrota. world/region,
Balance/Loot, runtime, persistencia, quest y distribución siguen separados.
