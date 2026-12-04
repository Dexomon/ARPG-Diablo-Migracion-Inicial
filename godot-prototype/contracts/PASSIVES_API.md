# Contrato A/C · Atlas piloto PAS-01

A precarga únicamente `res://scripts/passives/passive_atlas.gd`. Las reglas pertenecen a una instancia RefCounted. Cada operación recibe y devuelve datos independientes. Un cambio aceptado incrementa revision en uno. Las consultas preservan el perfil.

```gdscript
const Atlas := preload("res://scripts/passives/passive_atlas.gd")
var atlas = Atlas.pilot()
var authority := {"characterId":"p1","cls":"paladín","earned":["nivel/1"],"jewels":[]}
var profile: Dictionary = atlas.empty("paladín",authority)
var preview: Dictionary = atlas.quote(profile,"egida-1",authority)
# {"path":["egida-1"],"cost":1,"affordable":true}
var next: Dictionary = atlas.allocate(profile,"egida-1",authority)
if not next.is_empty():
	profile = next
var raw: String = atlas.serialize(profile,authority)
var restored: Dictionary = atlas.deserialize(raw,authority,1)
# Otro characterId devuelve {}. El saldo del perfil restaurado es cero.
```

A proporciona characterId (String no blanco), cls, earned y opcionalmente jewels (IDs únicos propios). Se acepta paladín sólo en la frontera de creación y autoridad. El perfil conserva paladin y raiz-paladin. Las otras clases son guerrero, cazador, arcanista, asesino, nigromante y monje. Los únicos recibos válidos son nivel/1…70, campaña/1…30 y endgame/1…20. La lista guardada puede ser subconjunto de la autorizada. Sólo A decide qué eventos reales acreditan un recibo.

**Perfil v3.** version (int 3), atlas (String atlas-piloto-2), hash (SHA-256 de las reglas), characterId, cls, revision (entero seguro no negativo), allocated, earned y plan (listas de IDs), masteries y jewels (pares [nodo,elección]). Huella piloto: `1e9223868f43cfc6d7511fc40d3eaf4336b483246fb6de91c5d6c8b79245a841`. Orden lexicográfico por unidades UTF-16. La presentación queda fuera del hash. Restaurar con autoridad independiente del texto.

| Método | Resultado |
|---|---|
| static pilot(), static create(definition: Dictionary) | Instancia o null ante grafo inválido. definition contiene id, nodes y edges como pilotDefinition(). |
| snapshot() | Dictionary con nodes, edges, regions y roots. Cada región contiene id y nodeIds. Las raíces son gratuitas e implícitas. |
| empty(cls, authority) | Perfil inicial con los recibos autorizados. |
| balance(state, authority) | {spent, remaining}. |
| quote(state, target, authority) | {path, cost, affordable}. path contiene sólo compras nuevas. |
| allocate(state, key, authority), refund(state, key, authority) | Estado nuevo si conserva conectividad, saldo y requisitos. Máximo tres claves. |
| sync_points(state, authority) | Sincroniza earned después de verificar el respaldo del estado anterior. |
| reset(state, authority), plan(state, ids, authority) | Reiniciar libera asignaciones y elecciones, preservando objetivos y recibos. Planificar conserva el saldo. |
| mastery(state, key, choice, authority), socket(state, key, jewel, authority) | Sustituyen la elección; null la retira. Maestría requiere sus dos notables y la joya sólo puede ocupar un engarce. |
| serialize(state, authority), deserialize(raw: String, authority, expected_revision = null) | Texto JSON canónico o perfil normalizado, con verificación opcional de revisión. |

state y authority son Dictionary; IDs son String y colecciones Array. Rechazo de dominio: {} para operaciones de perfil, "" para serialize y null para create. Conservar el estado anterior ante rechazo. deserialize utiliza el parser JSON de Godot antes de validar el esquema; no usarlo como validador léxico de documentos JSON externos. No hay exportación de estadísticas: las intenciones de diseño del piloto carecen de equivalencia numérica demostrada.
