# WORLD_API — GODOT-008B-WORLD-CORE

Contrato v1 del mapa lógico terrestre de Edran. No define metros, posiciones,
colliders, escenas, NPC, combate, misiones, recompensas, guardado ni canon
geográfico. La autoridad correspondiente sigue en A. Los dos scripts extienden
`RefCounted`, no necesitan autoload ni los núcleos balance/loot/dungeons/activities.

## 1. Convenciones y tipos

- Las claves y los IDs son sensibles a mayúsculas. Todos los resultados son
  valores nuevos o copias defensivas (incluidos los arrays anidados).
- Los tipos de Godot son `String`, `int`, `bool`, `Dictionary`,
  `Array[String]`, `Array[Dictionary]`. Los registros tienen exactamente
  las claves indicadas. Las consultas desconocidas devuelven `{}`, `[]`
  o `false`, según su tipo de retorno. Las mutaciones fallidas no cambian estado.
- `character_id` y `event_id`: 1–80 caracteres ASCII de
  `[A-Za-z0-9:_/-]`. A suministra la identidad estable de perfil y un ID
  de evento de viaje **único para ese perfil**, incluso entre sesiones.
  Los IDs de zona y puerta son los del catálogo, no valores libres.
- La versión del catálogo es `WorldCatalog.VERSION == "edran-world-1"`
  (constante, no clave de Zone o Gate); la del estado de viaje es
  `WorldTravel.VERSION == "edran-world-travel-1"`.
- Los nombres WorldCatalog/WorldTravel en este documento son alias de
  `preload`, no clases globales registradas.

## 2. Catálogo — scripts/world_core/world_catalog.gd

| Método estático | Retorno / semántica |
|---|---|
| `get_zone(id: String) -> Dictionary` | Zone, o vacío si no existe |
| `list_zones() -> Array[Dictionary]` | Las 40 Zone, orden estable descrito abajo |
| `list_neighbors(id: String) -> Array[String]` | Destinos de puertas salientes, orden lexicográfico; vacío si ID inválido |
| `get_gate(from_id: String, to_id: String) -> Dictionary` | Gate dirigido existente o vacío (mismo ID también inválido) |
| `validate_catalog() -> bool` | Autocomprobación del catálogo fijo: metadatos, IDs, puertas, reciprocidad, conectividad BFS desde town |

### Zone (7 claves)

| Clave | Tipo | Dominio |
|---|---|---|
| id | String | ID técnico de la tabla inferior |
| name | String | Nombre visible legacy, con acentos |
| kind | String | hub, field, cave, house, lair, ruins, mine, basement, interior |
| actIndex | int | -1 para hub/interior, 0..4 para las otras |
| safe | bool | true sólo hub/interior; etiqueta, no aplica inmunidad |
| services | Array[String] | Vacío salvo el servicio único de cada interior |
| gateIds | Array[String] | IDs de puertas salientes, en el mismo orden que list_neighbors |

### Gate (4 claves)

| Clave | Tipo | Ejemplo |
|---|---|---|
| id | String | gate/town/f0 |
| from | String | town |
| to | String | f0 |
| returnGateId | String | gate/f0/town |

### Zonas

Para cada prefijo con N=0..4, el nombre es el rótulo indicado seguido de
` · ` y el nombre de acto, literalmente de ACTS/BIO/ZK. El orden de
`list_zones()` es town, las siete familias en el orden de esta tabla
(cada una de 0 a 4), y los cuatro interiores en orden de 0 a 3.

| ID | Nombre/rótulo | kind | actIndex | safe | services |
|---|---|---|---|---|---|
| town | Refugio | hub | -1 | true | [] |
| fN | Campos | field | N | false | [] |
| cN | Cueva | cave | N | false | [] |
| hN | Casa abandonada | house | N | false | [] |
| lN | Guarida | lair | N | false | [] |
| rN | Ruinas | ruins | N | false | [] |
| mN | Mina | mine | N | false | [] |
| sN | Sótano | basement | N | false | [] |
| i0 | Herrería | interior | -1 | true | [blacksmith] |
| i1 | Tienda del Mercader | interior | -1 | true | [merchant] |
| i2 | Gremio de Aventureros | interior | -1 | true | [guild] |
| i3 | Templo de la Aurora | interior | -1 | true | [temple] |

| N | Nombre de acto |
|---|---|
| 0 | Bosque Maldito |
| 1 | Desierto de Ceniza |
| 2 | Cumbres Heladas |
| 3 | Ciudadela Caída |
| 4 | Abismo Infernal |

### Puertas (43 pares, 86 dirigidas)

Cada fila significa ambos sentidos, no hay otras puertas. No se conectan
campos por fuera del rango, ni minas/ruinas directamente con town.

| Enlace | Índice | Pares |
|---|---|---:|
| town ↔ fN | 0..4 | 5 |
| fN ↔ f(N+1) | 0..3 | 4 |
| fN ↔ cN/hN/lN/rN | 0..4 | 20 |
| cN ↔ mN | 0..4 | 5 |
| hN ↔ sN | 0..4 | 5 |
| town ↔ iN | 0..3 | 4 |
| **Total** | | **43** |

El catálogo sólo reproduce conectividad técnica, no orden de campaña
ni equivalencias con REG-* del atlas. No hay bloqueo por nivel/acto.
`d0`, `d9`, mar e islas dinámicas quedan fuera de esta versión.
Los servicios son etiquetas, no operaciones.

## 3. Viaje — scripts/world_core/world_travel.gd

Instancia independiente por personaje; iniciar con configure **o** restore_state,
nunca ambos en la misma instancia. Una configuración/restauración exitosa es
única; una fallida puede reintentarse. No hay movimiento automático.

| Método | Retorno / semántica |
|---|---|
| `configure(character_id: String) -> bool` | Estado inicial town, descubierto sólo town, revisión 0, sin recibos |
| `snapshot() -> Dictionary` | TravelState defensivo; vacío antes de configurar/restaurar |
| `can_travel(to_id: String, mode: String) -> bool` | Permiso lógico actual, no prueba de contacto físico |
| `quote_travel(to_id: String, mode: String, event_id: String) -> Dictionary` | TravelQuote si permiso e ID nuevo; no modifica estado |
| `commit_travel(quote: Dictionary) -> bool` | Revalidación y transición en memoria, una vez; no recompensa |
| `restore_state(input: Dictionary, expected_character_id: String) -> bool` | Valida y restaura TravelState completo en instancia vacía |

### TravelState (6 claves)

| Clave | Tipo | Restricción |
|---|---|---|
| version | String | edran-world-travel-1 |
| characterId | String | Identidad de perfil, ASCII seguro de 1..80 |
| currentZone | String | Zona conocida e incluida en discovered |
| discovered | Array[String] | 1..40 zonas únicas, orden de primera visita; town primero |
| revision | int | 0..4096, igual al número de recibos |
| travelReceipts | Array[String] | 0..4096 recibos únicos en orden de confirmación, todos conservados |

### TravelQuote (8 claves)

| Clave | Tipo | Restricción |
|---|---|---|
| receiptId | String | travel/{characterId}/{eventId}, máximo 168 caracteres |
| characterId | String | Perfil actual |
| fromZone | String | Zona actual al cotizar |
| toZone | String | Zona conocida, distinta de fromZone |
| mode | String | gate o waypoint |
| gateId | String | ID de puerta real si gate, cadena vacía si waypoint |
| revision | int | Revisión previa a confirmar |
| eventId | String | ID de evento ASCII seguro de 1..80 |

### Permisos y transición

- gate: sólo una puerta dirigida declarada desde currentZone a toZone.
  Puede descubrir una zona nueva; A debe verificar contacto con la puerta.
- waypoint: destino hub/campo ya descubierto; origen hub, interior o campo.
  No se permite desde cave/house/lair/ruins/mine/basement ni hacia interiores.
  Esta política provisional no implementa objetos de waypoint ni activación
  física; es más restrictiva que algunos viajes del navegador.
- Mismo destino, modo desconocido, instancia vacía o cap alcanzado: false.
- quote es una consulta pura, no reserva recursos ni garantiza éxito posterior.
  Pueden emitirse cotizaciones concurrentes; sólo la primera confirmación
  válida para esa revisión tiene efecto.
- commit exige exactamente las ocho claves y tipos (revision int estricto),
  regenerando la cotización con destino/modo/evento actuales y comparando el
  registro completo. Rechaza cotizaciones incompletas, contradictorias,
  obsoletas, de otro perfil o con recibo repetido. Al confirmar: cambia zona,
  agrega descubrimiento sólo si es nuevo, registra recibo, aumenta revision en 1.
- El límite de 4096 viajes por estado falla cerrado: no hay purga, rotación
  automática ni reutilización de IDs. A/B deberán acordar migración/rotación
  que preserve la idempotencia antes de superar ese límite.
- Los recibos pertenecen al perfil y no certifican premios. Como el formato
  acordado deja usar "/" en ambos IDs, una cadena aislada puede ser ambigua
  entre perfiles distintos; usar (characterId, receiptId) en cualquier ledger
  externo compartido, nunca receiptId global sin contexto.

### Restauración y seguridad

Sólo TravelState canónico, seis claves y tipos, versión/identidad exactas,
controles de longitud antes de iterar, sin copiar estructuras desconocidas.
Se acepta revision float finito e integral (p.ej. JSON parse de 4.0), se
normaliza a int sin truncamiento; se rechaza fracción, bool, NaN, infinito y
fuera de rango. Los arrays recibidos pueden ser no tipados, pero cada elemento
debe ser String válido. Se comprueba unicidad, prefijo de recibos del perfil
esperado y longitud/decoración del evento, cantidad de viajes y zona actual.
Estado 0 exactamente inicial; al menos dos zonas si hay viajes; cada nuevo
descubrimiento debe ser vecino de alguna zona descubierta anteriormente;
si todos los viajes fueron primeros descubrimientos, currentZone debe ser
el último. No se reconstruye una historia exacta de cada camino: los recibos
no contienen el itinerario. Los estados se construyen en variables temporales
hasta validar todo, luego se instalan copias propias.

No es autenticación ni anti-cheat: una cotización es un valor reproducible
(no tiene firma secreta), y una modificación que forme otra cotización válida
para la revisión actual no prueba ni invalida contacto real. La escena y el
controlador confiable de A deben tener autoridad para pedir/confirmar viajes;
el estado restaurado no autoriza dinero, XP, loot, misión ni acceso narrativo.
El límite de entradas tampoco reemplaza limitar el tamaño del archivo antes
de parsear JSON, responsabilidad de persistencia A.

## 4. Integración sugerida (no implementación de escena)

```gdscript
const WorldCatalog := preload("res://scripts/world_core/world_catalog.gd")
const WorldTravel := preload("res://scripts/world_core/world_travel.gd")
var travel := WorldTravel.new()
# A provee ID de perfil confiable:
travel.configure("hero-01")
var door := WorldCatalog.get_gate("town", "f0")
# A verifica que el personaje está físicamente en door.id y puede salir.
var quote := travel.quote_travel("f0", "gate", "session-01:travel-1")
# A prepara/valida escena destino, puerta de retorno y posición inicial;
# si falla, descarta quote y deja intacta escena anterior.
# Inmediatamente antes del swap, A revalida contacto y contexto.
if not quote.is_empty() and travel.commit_travel(quote):
    # A hace swap de escena ya validada y sincroniza perfil/persistencia.
    var state := travel.snapshot()
    # state.currentZone == "f0"; revision == 1
```

La preparación debe terminar antes de commit; A coordina el paso final de
escena/estado/persistencia como una operación coherente, no una segunda
transición a voluntad. No hay rollback automático ni reenvío de recompensas
por B. Si A detecta fallo antes del commit, descarta la escena provisional.
Tras commit, A debe completar/reconciliar el cambio usando el snapshot
confirmado; no repetirlo como si fuera un viaje nuevo. Para cargar, crear
instancia nueva y llamar restore_state con identidad del perfil, no confiar
en un characterId leído sin verificar. El guardado, su atomicidad y su
migración quedan a cargo de A.

No añadir llamadas a XP, botín, oro, materiales, progresión, actividades ni
guardado desde este módulo.
