# WAYPOINT_API — 046B / edran-waypoint-1

Standalone data, projection and UI boundary for the stones of passage. The
integration owner (A) remains the authority for discovery, permissions, physical
contact, travel/return, combat and persistence. No dependency on a scene tree,
save file, player or arena in the core. All dictionaries/arrays are new values.

## Catalog — scripts/waypoint_core/catalog.gd (RefCounted)

Static `get_waypoint(id: String) -> Dictionary`, `for_zone(zone_id: String) ->
Dictionary`, `list_waypoints() -> Array[Dictionary]`. Unknown IDs yield {}.
36 IDs: waypoint/town + waypoint/{f,c,h,m,s,r,l}{0..4} in WorldCatalog order.
No generated suffix, seed, character or translated title in the ID.
Each descriptor:

| Key | Type | Meaning |
|---|---|---|
| id, zoneId, name, zoneName, kind | String | Stable IDs, display names, WorldCatalog kind |
| actIndex, minLevel | int | Existing catalog values, not an access check |
| referenceId | String | First catalog landmark ID, or empty; not a coordinate |
| destinationSupported | bool | v1 hub or field only |

## Placement — scripts/waypoint_core/projection.gd (RefCounted)

Static `project_town() -> Dictionary`;
`project_region(layout: Dictionary, sites: Array, extra_reserved: Array = [])
-> Dictionary`. Input layout must pass RegionValidator (edran-region-1);
sites are actual SitePlanner placement rows {siteId:String,x:int,y:int,sector:int},
zero to 16, not catalog descriptors. Supply the actual active placements,
including secrets (reserved but not disclosed). Optional extra_reserved is up
to 256 distinct interior floor cells {x:int,y:int} (landmark footprint,
additional runtime obstacles/encounter footprint). Do not pass arbitrary world
coordinates or extrapolate from descriptors. Invalid or no safe candidate: {}.
Caller must omit marker and travel availability if projection fails.

| Key | Type | Meaning |
|---|---|---|
| version | String | edran-waypoint-placement-1 |
| waypointId, zoneId, layoutVersion | String | Stable IDs and layout version |
| seed, level, difficultyIndex | int | Actual region identity; town -1,0,-1 |
| cell | Dictionary | {x:int,y:int} for region, {} in town |
| position | Dictionary | {x:float,y:float,z:float}, cell center 9m field/6m secondary; town (0,0,0) |
| nearSiteId | String | Nearby non-secret actual POI within 12 cardinal steps, or empty |
| roadDistanceCells | int | 0..6 cardinal steps from entrance/gate/visible-POI route tree |

Deterministic BFS from entrance and cardinal paths to gates and visible POIs,
then nearest POI and distance to that route; stable seed-based tie-break.
Prefer distance >=4 cells from entrance/gate/spawn, >=3 from props/sites; if
no such cell, choose compact fallback >=3 and >=2 respectively. All placements
require four neighboring floor cells, no overlap with extra footprints (>=2
Manhattan distance), reachable entrance and bounded road distance. No marker
on gate/entrance/spawn/prop/site. Coordinates describe candidate geometry only:
A must verify actual collision/navmesh, current layout identity and contact
(and reserve other actual footprint cells). Town at plaza center, separate
from portals; check runtime clearance after any refuge revision.
For future edran-region-2: preserve waypoint IDs, derive from final expanded
layout with a new adapter and scale; never reuse v1 cell/position or silently
convert v2. Do not mint extra IDs for procedural variants.

## Provider snapshot and presentation model — scripts/waypoint_core/destinations.gd

Static `project(authority: Dictionary) -> Dictionary`; exact keys and
types; invalid returns {} (fail closed). No authority is inferred from
minLevel, POI proximity, discovery alone, local UI state or catalog.

| Input key | Type |
|---|---|
| characterId | String 1..80 ASCII letters/digits/ - / : _ |
| revision | int 0..9007199254740991, monotonically increasing per character |
| currentZone | String, known WorldCatalog, DungeonCatalog or arena |
| discoveredZoneIds | Array, unique known WorldCatalog Strings, <=40 |
| unlockedWaypointIds | Array, unique known waypoint Strings, <=36, discovered zones only |
| availableWaypointIds | Array, unique known unlocked supported waypoint Strings, <=36, not current zone |
| destinationReasons | Dictionary String waypointId -> nonempty String <=180; only unavailable destinations |
| atWaypointId | String, empty or unlocked point of current zone after authoritative contact |
| actorAlive, inCombat, travelBlocked, canReturn | bool |
| returnReason, channelReason | String <=180 |
| channelState | String idle/channeling/cancelled |
| channelRemainingMs | int 0..60000; positive iff channeling |

Known world current zone must be discovered; cancelled requires reason.
All data provided by A; none written to profile by B. Town unlock likewise
provider-controlled. Channel status is presentation only; no clock, teleport,
or cancellation simulated by production scripts.

Result keys: version:String=edran-waypoint-model-1, characterId:String,
revision:int, currentZone:String, atWaypointId:String,
destinations:Array[Dictionary] (36 rows {waypoint:Dictionary (descriptor above),
discovered:bool,unlocked:bool,allowed:bool,reason:String}),
returnAllowed:bool, returnReason:String, channelState:String,
channelRemainingMs:int, channelReason:String, inCombat:bool, travelBlocked:bool,
actorAlive:bool.

Current WorldTravel v1 supports waypoint destination hub/field only; this
model is even stricter on origin (hub/field with confirmed contact), and
blocks combat, death, travel locks and channeling. Interior, secondary, arena
and dungeon may display state but cannot travel. Secondary markers can be
discovered/activated externally but are not travel destinations until A
extends WorldTravel in a future contract. Return requires current field,
activated town, explicit canReturn and safe provider state; no contact required.
Proposed return flow for A: 3s game-time channel (pause-aware), cancel on damage,
combat, context/character change or lock; on completion revalidate all authority
and actual hub arrival; never silently teleport on UI interaction. No editing
of frozen WorldTravel, save, loot/rewards, arena, player or other contracts.
