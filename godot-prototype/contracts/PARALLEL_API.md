# Contrato de integración compartido v1 · GODOT-002B/002C/004A
Fecha 2026-12-04. Especificación de fronteras entre agentes, no de las variables internas de cada archivo. Git es la autoridad. Núcleo publicado #35 `cd0330d55d4757230e53c990bb5510072c55538e`, gameplay #36 `e3857399ef323aa9970a378e9e1e810af34e5dc4`. Las firmas de Loot/Balance publicadas se mantienen. La API de Gemas se confirmó mediante PR #37 `6aea1b3b7cba9883e75a3086ad030ead64350f79` y el puente de ChatGPT. La próxima interfaz de economía está propuesta en [CODEX_002D_NEXT.md](CODEX_002D_NEXT.md); no se declara implementada.

## 1. Propiedad y dependencias

| Ruta | Dueño | Importa / consume | No debe importar |
|---|---|---|---|
| `balance/` | Codex | tablas y funciones puras | nodos, inventario, escenas |
| `loot/api.gd` y otros módulos Loot | Codex | Balance | gameplay |
| `loot/gems_api.gd` | Codex | Loot API, Balance; opcional módulos privados | gameplay, UI |
| `scripts/integration/loot_bridge.gd` | ChatGPT | API pública Loot | internos de RNG |
| `scripts/integration/reward_issuer.gd` | ChatGPT | bridge; contexto autorizado | animaciones |
| `scripts/integration/equipment_stats.gd` | ChatGPT | bridge, Balance public API | efectos de UI |
| `scripts/items/`, `progression/`, escenas | ChatGPT | adaptadores, estado y señales | internos privados de Codex |
| `assets/` y preparación Blender | Antigravity | contrato de nombres y animaciones | fórmulas de balance |
| `contracts/`, `INSTALL_ORDER.md`, ensamblador | ChatGPT | firmas públicas confirmadas | estado mutable de una escena |

Las flechas no son bidireccionales. Nodes → adaptadores → funciones puras. No usar autoload/globales para ocultar dependencias. No escribir fuera de rutas asignadas ni fusionar ramas sin autorización. Cualquier cambio rompedor requiere nuevo contrato/versionado. Las funciones se llaman por nombre y tipo, no por orden de pegado.

## 2. Convenciones

- `String` no vacío para ID, clase, ranura y códigos. IDs con identidad exacta; no localizarlos ni convertir a int. IDs Loot pueden superar 120 caracteres y contener JSON escapado.
- `int` para contadores, niveles, cantidades, recibos; rango seguro de JS 0…9007199254740991 salvo límites específicos. Validar JSON numérico integral **antes** de convertir. `float` finito para estadísticas, XP y porcentajes (0.05 = 5%).
- `Dictionary` y `Array` intercambiados por copias profundas; no retener/mutar entradas. Funciones estáticas puras; ante dominio inválido devolver `{}` (o `false` para predicados); nunca una pieza simulada como válida.
- Clases: guerrero, cazador, arcanista, paladín, asesino, nigromante, monje. Ranuras: arma, casco, pecho, guantes, botas, anillo, amuleto. Niveles 1–70. El término "demo" no equivale a Loot 2.0.

## 3. Loot 2.0 (publicado) — contexto y objeto canónico

`res://loot/api.gd` (RefCounted, métodos estáticos):

```gdscript
generate(context: Dictionary, seed: int, ordinal: int = 0) -> Dictionary
verify_generated(item: Dictionary) -> bool
can_equip(item: Dictionary, character_class: String, level: int) -> bool
base_catalog() -> Array[Dictionary]
rarity_probabilities(context: Dictionary) -> Dictionary
```

| Campo contexto | Tipo | Dominio |
|---|---|---|
| encounterId | String | 1…128 unidades UTF-16 tras validar no vacío |
| rewardId | String | 1…128 unidades UTF-16, único por emisor |
| source | String | normal, élite, minijefe, jefe, contrato, alijo, fisura, fisura-extrema |
| encounterLevel | int | 1–70 |
| difficultyIndex | int | 0–23; 4+ Tormento exige nivel 70 y desbloqueo |
| cls | String | clase autorizada |
| playerLevel | int | 1–70, snapshot previo a premio |
| unlockedTorment | int | 0–20, predeterminado 0 |
| highestRift | int | 0–100, predeterminado 0 |
| seed (argumento) | int | uint32 0–4294967295 |
| ordinal (argumento) | int | uint32 0–4294967295, distingue premios de un evento |

Pieza canónica (no renombrar camelCase):

| Campo | Tipo/contrato |
|---|---|
| id | String, identidad de encounterId/rewardId/ordinal; no incluye seed |
| baseId, name, slot | String, base y etiqueta del catálogo |
| ilvl | int 1–130 |
| requiredLevel | int 1–70 |
| rarity | String común/poco común/épico/legendario/mítico |
| quality | String ordinaria/ancestral/primordial |
| displayRarity | String, etiqueta visible |
| budget, spent | float finito, presupuesto y gasto |
| allocation | Dictionary stat → float puntos |
| affixes | Array[Dictionary], cada elemento {id:String,stat:String,points:float,value:float,category:String,source:String} |
| rolls | Array[Dictionary] de {stat:String,roll:float,maxPoints:float} |
| weapon | float, base de arma histórica (NO sumar a baseWeaponDps) |
| baseWeaponDps | float, DPS calibrado |
| baseAPS | float, ataques/segundo de base |
| smart | bool |
| naturalSockets, maxSockets | int 0–3 |
| sockets | Array de null, tamaño naturalSockets en original |
| schemaVersion | int, 2 |
| rulesVersion | String, "2.0-007D.1" |
| origin | Dictionary: contexto normalizado + originalItemLevel:int + seed:int + ordinal:int + rulesVersion:String |

`allocation` falta en el objeto JS devuelto: materialícese sólo desde los puntos de afijos antes de validación Godot; no eliminarlo de originales Godot. El adaptador de gameplay no importa JS ni altera piezas. Serializar con `JSON.stringify(item, "", false, true)`. No redondear el objeto almacenado.

## 4. Gameplay (implementado en GODOT-002B-INTEGRATION)

`loot_bridge.gd`: `enable()->bool`, `ready()->bool`, `generate(context:Dictionary,seed:Variant,ordinal:Variant=0)->Dictionary`, `valid(piece:Variant)->bool`, `can_equip(piece:Dictionary,cls:String,level:int)->bool`, `view(piece:Dictionary)->Dictionary`. view contiene id, slot, baseId, name, requiredLevel, ilvl, displayRarity, quality, naturalSockets, maxSockets. Sólo presentación, nunca objeto original.

`reward_issuer.gd`: constructor (bridge, encounter_id:String, seed:int), instancia por sesión; `issue(reward_id:String,source:String,encounter_level:int,cls:String,player_level:int)->Dictionary`, `has_receipt(reward_id:String)->bool`, `count()->int`. Fuente normal/jefe/alijo en la arena. ID de recompensa se consume sólo si se devuelve pieza verificada; el emisor guarda ID de pieza, no reemite. El cofre conserva pieza pendiente al llenarse la mochila. No se persiste. El ID de sesión es aleatorio, único en la práctica; las bajas reciben ID estable de spawn. XP y oro existentes aún son de entrenamiento.

`inventory.gd`: `mode()->String` (demo|loot2|unavailable), `configure_loot2(bridge)->bool` (antes de crear objetos), `capacity:int` (24 demo), `character_class:String`, `level:int`, `bag()->Array[Dictionary]`, `equipment()->Dictionary` (slot → original canónico en loot2), `owns(id:String)->bool`, `add(item:Dictionary)->bool`, `equip(id:String)->bool`, `unequip(slot:String)->bool`, `label_for(item:Dictionary)->String`, `details_for(item:Dictionary)->String`. Señal `changed` sin argumentos al confirmar mutación. Nunca mezclar esquema demo y real. No exponer punteros a objetos internos.

`progression.snapshot()->Dictionary`: level:int, paragonRank:int, xp:float, required:float, totalXp:float, phase:String (level/paragon), receiptCount:int. `grant(event_id:String,amount:Variant)->Dictionary`: eventId:String, amount:float, levelUps:int, paragonUps:int, state:Dictionary; {} si inválido.

`equipment_stats.gd`: `enable(loot_bridge)->bool`, `ready()->bool`, `required(phase:String,index:int)->float`, `evaluate(cls:String,state:Dictionary,equipment:Dictionary)->Dictionary`. Salida: mode="balance_equipped", raw:Dictionary stat→float, effective:Dictionary stat→float, equipmentCount:int, contributions:Array de {id:String,category:String,source:String,stat:String,value:float}. Base de cada pieza vía `balance/power.gd.base_stats(slot:String,ilvl:Variant,aps:float)`, arma calibrada y cuatro bases de armadura; afijos se agregan exactamente una vez. Evaluador `balance/character.gd.evaluate(cls:String,level:Variant,modifiers:Array,paragon:Dictionary,base_aps:float)->Dictionary` devuelve raw/effective; no duplicar estadísticas de entrada. Estado de salud/daño real sigue separado.

## 5. API publicada — gemas (GODOT-002C, #37)

Fachada estática `res://loot/gems_api.gd` (RefCounted por herencia), confirmada contra #37:

```gdscript
gem(input: Variant) -> Dictionary
gem_effect(input: Dictionary, slot: String, conditions: Dictionary = {}) -> Dictionary
rank_cost(rank: Variant) -> int
socketed_item(original: Dictionary) -> Dictionary
verify_socketed(input: Variant) -> Dictionary
socket_quote(input: Dictionary, method: String = "catalyst", catalyst: String = "universal") -> Dictionary
workshop(input: Dictionary) -> Dictionary
transact(state: Dictionary, command: Dictionary) -> Dictionary
contributions(equipment: Array, character_class: String, level: Variant, conditions: Dictionary = {}) -> Dictionary
gem_healing(max_health: float, heal_per_proc: float, procs_per_second: float, coefficient: float = 1.0) -> float
```

rank_cost devuelve -1 y gem_healing devuelve NaN si inválido. Los demás devuelven {} si inválido (un coste válido puede ser vacío dentro de resultado exitoso). Copias defensivas. No aceptar objetos demo ni modificar originales. `verify_socketed` devuelve envoltorio validado, no bool. `contributions` devuelve sólo aportes de gemas y efectos, NO vuelve a sumar bases de equipo; ChatGPT compone con `equipment_stats` cuando se apruebe la integración.

| Tipo | Campos exactos |
|---|---|
| Gem | id:String, type:String, kind:String (ordinary/legendary), rank:int, xp:int |
| Gem.type | rubi, zafiro, esmeralda, topacio, amatista, diamante; coloso, depredador, abismo, invocador, corona, pulso |
| Gem.rank/xp | ordinaria 1–10 y xp=0; legendaria 0–100 y xp dentro del siguiente umbral, 0 en 100 |
| Socketed | version:String "2.0-007E.1", original:Dictionary canónico 007D.1, added:int, sockets:Array[Gem o null] de longitud original.naturalSockets+added |
| Conditions | Dictionary de flags booleanos afterDodge, area, summon, alternating; predeterminado false |
| GemEffect | stat:String, value:float, active:bool |
| Wallet | gold,dust,weapon,armor,jewelry,universal: todos int no negativos |
| Workshop | items:Array[Socketed], loose:Array[Gem], wallet:Wallet, receipts:Array[String], rifts:Array[String] |
| TransactionSuccess | state:Workshop, cost:Dictionary moneda→int |
| ContributionOutput | contributions:Array[Dictionary {id,category,source,stat,value}], effects:Array[Dictionary {gemId,stat,value,active}], permanent:Array, conditional:Array, healPerProc:float, legendaryCount:int |

Cada comando contiene id:String y type:String. Añade:
- add: itemId:String, method:String (catalyst/materials, default catalyst), catalyst:String (weapon/armor/jewelry/universal, default universal).
- insert: itemId:String, index:int (base cero), gemId:String.
- remove: itemId:String, index:int.
- combine: gemIds:Array[String] exactamente tres distintos.
- riftXp: riftId:String, tier:int 1–100, inTime:bool, gemId:String.

Gemas legendarias: una por pieza, origen nivel 70; hasta tres activas por personaje nivel 70 sin tipo repetido. Gemas ordinarias no consumen afijos. Aportes de gema: `id="gema/"+gem.id`, category="gema", source=original.id. Curación potencial `healPerProc` no entra en Balance. No entregar wallet ni premios a gameplay hasta tener un único registro de transacciones y comprobación de autoridad de fisuras. La economía posterior debe decidir juntos cómo versionar objetos mejorados, consumos/recibos y contribuciones: no tratar pieza mejorada como generación original.

## 6. Puente de gemas de ChatGPT (probado, no conectado al taller jugable)
`scripts/integration/gem_bridge.gd` expone `enable(equipment_stats)->bool`, `ready()->bool`, `wrap_equipment(equipment:Dictionary)->Dictionary` (slot→Socketed), `evaluate(cls:String,state:Dictionary,wrapped:Dictionary,conditions:Dictionary={})->Dictionary`. La respuesta usa mode="balance_gems_preview", raw/effective, equipmentCount, contributions (bases+afijos+gemas), gemEffects, gemContributions, healPerProc, legendaryCount. La curación potencial queda separada. Ninguno muta inventario, wallet ni vida; el taller futuro será su autoridad. `EquipmentStats.evaluate` admite cuarto parámetro opcional `gem_sources:Array=[]`, sólo desde el puente validado, identifica source como ID de una pieza equipada y category="gema". No sumar permanent/conditional de nuevo: son subconjuntos de contributions.

## 7. Pruebas y entrega
Codex prueba módulos puros contra JS y no importa rutas de gameplay. ChatGPT prueba la frontera con el código publicado mediante ensamblado temporal; nunca copia los archivos privados a la rama de gameplay. Antigravity revisa arte, rendimiento y pruebas externas. Usar el manifiesto `INSTALL_MANIFEST.json` del ensamblador para identificar los commits exactos. La economía propuesta no es una API disponible. El núcleo y el puente de gemas se incluyen en el montaje, pero la escena aún no tiene taller ni modificadores de daño reales.

## GODOT-002C-WORKSHOP-GAMEPLAY — autoridad de sesión (ChatGPT)
Base de gameplay #38 fafe9d3, núcleo #39 7818be89. No cambiar módulos Codex. El ensamblador incorpora el núcleo exacto sin merge. T abre taller; I inventario. `scripts/workshop/workshop_authority.gd` es dueño exclusivo del snapshot de taller; UI jamás escribe balances, historias o sockets. Contrato:
- `enable(inventory, equipment_stats, run_id:String)->bool`, una vez, modo loot2, dependencias disponibles. `ready()->bool`, `snapshot()->Dictionary {shop,economy}` copia profunda o {}.
- `execute(type:String,fields:Dictionary={},receipt:String="")->Dictionary {receipt,cost,gain}` o {} sin mutación. Tipos add, insert, remove, combine, fabricate, star, enchant, reforge, salvage. Campos de #37/#39 sin cambios; el controlador asigna id/type/seed. No expone income ni riftXp. Recibos compartidos entre los dos dominios. `quote(type,fields)->Dictionary` consulta sin mutar (economía y add); no garantiza elegibilidad ni fondos.
- `inspect(item_id:String)->Dictionary` materialización #39; `enchant_options(item_id:String)->Array` consulta catálogo de afijos; `preview(cls:String,state:Dictionary,conditions:Dictionary={})->Dictionary` resultado de estadísticas con mode balance_workshop_preview. Condiciones admitidas por #37, escena no activa flags aún. La curación por proc no ingresa en stats ni vida de arena.
- `inventory.apply_workshop_owned(originals:Array,notify:bool=true)->bool` frontera interna del controlador: sólo originales canónicos, IDs únicos, equipo exacto retenido, límite mochila. El controlador valida ambos estados antes de confirmar, actualiza mochila sin publicación intermedia, publica snapshots definitivos y emite las dos señales. No es API para UI ni persistencia.
- `equipment_stats.evaluate(cls,state,equipment,gem_sources:Array=[],patches:Dictionary={})` y `gem_bridge.evaluate(cls,state,wrapped,conditions:Dictionary={},patches:Dictionary={})`. `patches` por ID original; replaceAffixIds exactos, affixes sustituye (no suma), starContributions añade un único ID estrella/. Originales inmutables, gemas por IDs gema/. Los respaldos sin núcleo conservan demo y falla cerrada.
- Recursos explícitos de laboratorio: 30000 oro virtual, 20 polvo, 30 metal, 15 esencia, 8 fragmentos, 3 rubíes normales R1 + zafiro R1. No se confunden con session.gold ni se mantienen tras R. No aplicar a daño/vida.
- Próximo núcleo de Codex GODOT-002E poderes, sets, Cubo: sólo rutas loot/, balance/ necesarias, tests/loot/, docs/codex/. No tocar autoridad, UI, inventario, escenas, ensamblador. Acordar y probar interfaces puras antes de integrar.

## GODOT-004B + 005A — combate y personaje (ChatGPT)
Base #40 `535dd3826f396c1112d93bb1611558aa80c59683`; núcleo exacto #39. Codex conserva propiedad de loot/, balance/, tests/loot/, docs/codex/. No cambiar #39 en montaje hasta revisar 002E.
- `scripts/integration/combat_bridge.gd`: `enable()->bool`, `ready()->bool`, `attack_profile(stats:Dictionary,skill:String="")->Dictionary` llama Balance.combat.attack y devuelve raw/critical/expected/dps. stats es **effective** de Character.evaluate, que ya incluye 0.0025*mainStat en additive; se pasa mainStat=0. Sólo ataque básico y warrior_cleave (coeficiente provisional 36/28). Desarmado usa Power.base_stats("arma",1,1.0).weapon. No duplica afijos.
- `outgoing(stats,skill,sample:float)->Dictionary{damage:int,critical:bool}`; sample en [0,1). `incoming(stats,level:int,physical:float,elemental:float,dodge_sample:float,block_sample:float)->Dictionary{damage:int,dodged:bool,blocked:bool}` usa defense con dodge y block discretos, shield=0. Redondeo a entero mínimo 1 sólo para daño positivo. Guardia provisional y esquiva activa permanecen. Los flags de escenario de gemas y curación por proc siguen sin aplicarse hasta definir autoridad de eventos (no inventar ventanas).
- `encounter(level:int,difficulty:int,archetype:String)->Dictionary` y `xp(profile,player_level:int)->float`. Escena congela perfil al spawn; esqueletos normal, jefe de arena clasificado minijefe, un nivel superior máximo 70. Dificultad 0..3; no tormento desbloqueado. `reward_issuer.issue(...,difficulty:int=0)`. Evento canónico runId/rewardId; `workshop.credit_encounter(context:Dictionary,claim_id:String)->Dictionary` únicamente desde Arena, nunca execute() UI. Coste/ganancia de taller en único wallet.
- `Health.resize(maximum:int)` conserva HP absoluto, recorta al nuevo máximo sin curar/resucitar. `Player.apply_calibrated_stats(refill:bool=false)->bool`. Refills sólo nueva expedición. `Abilities.configure_stats(effective)`: generación (1+resourceGeneration), coste (1-resourceCost), cooldown (1-cooldown); cooldown en curso no se recalcula. Ataque lleva snapshot de stats y APS al iniciar.
- `equipment_stats.evaluate(...,gem_sources=[],patches={},paragon={})`, `gem_bridge.evaluate(...,conditions={},patches={},paragon={})`, `workshop.preview(cls,state,conditions={},paragon={})`: argumentos nuevos al final; anterior compatible. `inventory.bind_equipment_validator(Callable)` sólo autoridad de taller; valida conjunto equipado antes de commit y `workshop.execute` valida próximo conjunto también, incl. leyendas duplicadas/límite. `wallet_gold()->int` lectura HUD sin copiar shop.
- `ParagonAllocation.new(progression)`, `available()->int`, `snapshot()->Dictionary` (ofensiva, defensiva, utilidad, dominio, int >=0), `assign(branch:String,amount:int=1)->bool`, `reset()->bool`, `restore_state(input)->bool`. Total <= rank, bloqueado antes de 70, sin XP propio. Reset gratis provisional. Paragon aplica curvas de Balance.
- Perfil schema `edran-character-1` y core `loot-2.0-007D.1/gems-2.0-007E.1/economy-2.0-007F.1`: {schema,core,cls:"guerrero",difficulty:int 0..3,progression:{level,paragonRank,xp,totalXp,receipts:Array[String]},inventory:{bag:Array[original],equipment:Dictionary[slot,original]},workshop:{shop,economy},paragon:{ofensiva,defensiva,utilidad,dominio}}. `CharacterProfile.capture(progression,inventory,workshop,difficulty,paragon)->Dictionary`; `reconstruct(input,loot,equipment,run_id)->Dictionary` {progression, inventory, workshop, paragon,difficulty} autoridades NUEVAS validadas juntas. No muta sesión viva; restaura canónicos por regeneración desde origen verificado. XP restaura con umbrales y recibos, límites 100000 recibos y rango 100000. Futuros schemas requieren migración explícita.
- `ProfileStore.candidates()->Array` devuelve {sequence,profile,slot}, newest first; `save(profile,preserve_slot:int=-1)->bool`. Dos archivos en user://edran-character, JSON envelope {format,payload,sha256}; payload JSON string de {sequence,profile}. Rechazo corrupción, selección del candidato semánticamente válido en Arena, sólo reemplaza el otro slot. No seguridad contra modificación intencional. No serializar Node, escenas, vida, pociones, loot sin recoger o quests. R reinicia expedición guardando personaje; F9 recarga checkpoint (pierde cambios no guardados).
- Modos: ensamblador calibrated_combat=true y loot2_enabled=true. `--demo` anula ambos; `--training` conserva Loot real y arena antigua; `--no-save` evita lectura/escritura de perfiles. No activar módulos 002E todavía. El siguiente adaptador de poderes deberá validar estado extenso, no duplicar las fuentes existentes.

## GODOT-002F — Integración de resonancias (Chat A)
Base #42 `58c498efac0bbc6415beb33951df0c30c028db3b`, núcleo 002E `fe413008f29d69f64fd4de74dca5d09ed27146ec`. APIs de Codex intactas. `resonance_bridge.gd` carga powers/sets/cube opcionales; `ready(), identity(original)->{unique,set}, create(), verify(cube,shop,economy), catalog(cube), quote(request,cmd), transact(request,cmd), resolve(cls,level,wrappers,cube,conditions)`. resolve usa sólo resolve_cube_powers.modifiers, presupuesto 100. verify reconstruye originales de extracción ya validados para normalizar números JSON.
- Workshop sigue siendo autoridad de `{shop,economy,cube?}`; `cube_ready(),cube_unlocked(),cube_catalog(),identity(original)`. execute acepta extract(itemId),ascend(itemId),transmute(itemId,slot),distill(),assign(family,powerId),clear(family); reserva id y seed, valida y confirma tres snapshots + mochila simultáneamente, output original nuevo o null. quote devuelve cost,gain,affordable para Cubo. Recetas salvo clear requieren nivel 70 y Maestro. Inventario valida que IDs consumidos no reingresen; extracción y transformación no consumen pieza equipada o con gemas. El UI no escribe ledgers. C panel con confirmar segundo clic, presupuesto conjunto e identidades.
- `equipment_stats.evaluate(...,paragon={},resonance_sources=[])` y GemBridge con mismo argumento final. Sólo categorías poder/set/cubo, IDs únicos cotejados por Balance. `Workshop.preview` añade resonance al resultado previo; filtra flags extendidos para gemas. Arena `_combat_snapshot(extra={})` deriva guard del efecto activo; area sólo al resolver Barrido (snapshot por cast), no al HUD global. Los flags afterDodge/singleTarget/lowResource/alternating/summon y curación de gemas permanecen apagados salvo llamadas de prueba, hasta definir ventanas y autoridad. Mantiene modo entrenamiento.
- Perfil `edran-character-1` conserva schema y cambia CORE a CORE_BASE + "/resonance-2.0-007G3.1"; la presencia cube debe corresponder al core. CORE_BASE sin cube se migra por reconstrucción a Cube.create_cube(); no se pierde historial previo. Se rechaza un perfil nuevo sin núcleo 002E o con evidencia inconsistente.
- **Paralelo Chat B GODOT-006A:** exclusiva propiedad de `scripts/dungeons/`, `tests/dungeons/`, `docs/GODOT-006A.md`, `contracts/DUNGEON_API.md`. Base #42. Chat A no modifica esas rutas. No modificar escenas/arena/inventario/balance/loot/ensamblador desde Chat B. El montaje futuro agregará sus rutas desde commit revisado. Contrato de mapa `generate(activity_id:String,seed:int,level:int,difficulty_index:int)->Dictionary` con version edran-dungeon-1, activityId, seed, level, difficultyIndex, width,height,tiles (0 piso/1 muro), rooms {id,x,y,width,height}, entrance/exit {x,y}, spawns {id,x,y,archetype,level,boss}; validate(layout)->bool; Run.configure(layout,run_id)->bool, snapshot(), record_defeat(spawn_id)->bool, can_exit()->bool, complete()->bool. Sin premios ni escritura en perfil desde núcleo procedural.

## GODOT-005B — Identidad de personaje y targeting (2026-12-04)

Contrato activo en la rama feat/godot-005b-character-classes; no cambia las funciones públicas de Balance, Loot, Gemas, Economía o Cubo. No crear una segunda autoridad de clase.
- `scripts/character/class_catalog.gd` estático: `DEFAULT: String = "guerrero"`, `IDS: Array` ids exactos, `valid(cls: Variant) -> bool`, `definition(cls: String) -> Dictionary` copia de `{id,name,attribute,color,reach,shape,asset,description}` o {}, `list_classes() -> Array` copias, `profile_directory(root: String, cls: String) -> String` (Guerrero mantiene root; paladín -> class-paladin, otros class-ID; inválido -> "").
- Arena: `selected_class: String`, `requested_class: String` (opcional en instanciación antes de _ready), `switch_character(cls: String) -> bool`. Solo calibrado; guarda primero si habilitado y recarga escena; false en clase inválida/actual, cambio en curso o guardado fallido. No mutar clase en vivo. `player.character_class`, `inventory.character_class`, `player.abilities.character_class` comparten identidad durante expedición. `edran/session_class` ProjectSettings en memoria únicamente; ninguna escritura al archivo project.godot.
- Perfil: `Profile.reconstruct(input: Dictionary, loot, equipment, run_id: String, expected_cls: String = "") -> Dictionary`. Si expected_cls no vacío, exigir igualdad exacta de cls; siempre valida IDs, compatibilidad y estado. Conserva edran-character-1 y los identificadores core previos. No escribir perfil ajeno en la carpeta activa. Para un mapa B usar la clase procedente del personaje; no fijar Guerrero ni crear otra partida.
- `Catalog.for_class(cls: String) -> Array[Dictionary]`: exactamente dos habilidades de entrenamiento por clase. `Catalog.get_skill(id: String) -> Dictionary`, `attack_coefficient(id: String) -> float` (daño base provisional / 28; 0 si no ofensiva/inválida). Conserva IDs históricos. `Player.skill_ids: Array` orden de slots, `try_skill(id: String) -> bool`; controlador conserva recurso, recarga y rechazo de clase ajena. Parámetros y coeficientes NO son port de SK/COST/UNLK.
- `Targeting.resolve(actor: Node3D, forward: Vector3, candidates: Array, skill: Dictionary, resolver: Callable = Callable()) -> int`: arc y circle multiblanco, single = enemigo vivo visible más cercano en arco y alcance, desempate por instance_id, no duplicados. `shape = self` se procesa antes en Player. Resolver obtiene target y retorna bool; flags `singleTarget` para single, `area` para arc/circle; no activar ambas ni deducirlas del texto de UI. El básico aplica forma/alcance del catálogo de clase. Alcance en unidades del mundo, no proyectil físico.
- `class_panel.gd`: recibe character_class, has_checkpoint: Callable(String)->bool, select_character: Callable(String)->bool, saving_enabled: bool antes de añadirlo. N abre selector, dos confirmaciones, selector no pausa enemigos. No instancia otro inventario ni escribe archivos. Solo modelo Guerrero; otras clases cápsulas con color local.

## GODOT-006B — Gameplay procedural, contrato de integración

Consume los 12 blobs del PR #44 fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a sin modificación. [DUNGEON_API.md](DUNGEON_API.md) sigue siendo autoridad del generador y objetivos. B conserva scripts/dungeons y scripts/activities. A posee scripts/world (escenas) e integration/dungeon_scene_bridge.

- DungeonSceneBridge.prepare(activity_id: String, seed: int, level: int, difficulty: int, run_id: String, battle) -> Dictionary: {} si inválido, o {layout: Dictionary, run: DungeonRun, profiles: Dictionary[spawnId -> Balance.encounter]}. Congela encounterLevel/archetype/difficulty. loot_source(archetype: String) -> String: frágil/normal/resistente→normal, élite/minijefe/jefe→mismo ID; no inventar fuentes. RewardIssuer ahora acepta élite. playerLevel se toma al resolver cada baja (requisito de WorkshopAuthority.credit_encounter y elegibilidad Loot); no confundir con nivel de encuentro congelado.
- Arena.start_dungeon(activity_id: String, seed: int = -1) -> bool, -1 significa escoger uint32, cualquier otro valor debe ser semilla válida. Solo calibrado, jugador vivo y nivel mínimo; sin transición en curso, ni otra expedición, ni guardado fallido. Arena.dungeon_layout es vista del layout, dungeon_run única autoridad de objetivos. No modificar desde UI/B. Se desmonta únicamente _zone (terreno y actores de encuentro), no Player/Inventory/Progression/Workshop/Paragon. No se persiste mapa. Se resetean combat timers, vida, recurso y pociones con Player.reset_expedition(destination: Vector3); equipo y progreso se conservan. Todos los loot pickups y enemigos anteriores se descartan.
- DungeonView.configure(layout) -> bool antes de add_child; instancia usa tiles[y][x] a X/Z con TILE=3.0, position_for(point) -> Vector3, tile_center(Vector2i)->Vector3, cell_at(Vector3)->Vector2i, walkable(Vector2i)->bool, next_waypoint(from_pos,target_pos)->Vector3, distance_tiles(from,to)->int (-1 si inaccesible), map_snapshot()->Dictionary copia. BFS inverso para persecución si ray bloqueado, 13 unidades de aggro; no NavMesh/multitudes. Enemy.path_provider opcional Callable(Vector3,Vector3)->Vector3. Arena anterior sin provider.
- Enemigo lleva meta dungeon_run_id/dungeon_spawn_id/reward_id:String. Señal real de derrota (health no viva, padre actual, run actual), primero DungeonRun.record_defeat y session.award; emite XP e ingreso y pieza con autoridades previas. claim/event ID = run_id+"/"+reward_id, encounterId=run_id. RewardIssuer nuevo por run, no segundo ledger. Recompensas de objetivos o cierre adicionales no implementadas. Income/loot/XP mantienen contratos separados de #42; no transacción atómica conjunta ante error excepcional de autoridad; error visible y no reemitir muerte arbitraria. Futura 006D debe introducir transacción explícita para premios de actividad.
- DungeonPortal.set_unlocked(bool), in_reach(actor)->bool (<=1.45 U). Arena.try_dungeon_exit()->bool exige salud, sin panel, Run.can_exit, contacto + ray, guardar si habilitado, Run.complete exactamente una vez, luego volver arena con nuevas identidades de encuentro. E recoge primero si hay pickup válido. Arena.abandon_dungeon()->bool exige guardado si habilitado, sin completar ni extra reward. R en derrota abandona; en vida abre confirmación. N/F9 bloqueados en mazmorra; F6 guarda personaje (reanuda arena nueva), F7/F8 sólo futura dificultad, I/T/P/C comparten exclusión de M. Al volver no sumar kit inicial. --no-save mantiene autoridades en memoria hasta cerrar/reload.
- Para 006C/006D: no reutilizar DungeonRun como autoridad de rift/contract, no asumir que matar un arquetipo cuenta como actividad ganada. B envía resultado/receipt estable y A decide liquidación; 006B no cambia ACTIVITY_API ni añade piedras/Tormento.
