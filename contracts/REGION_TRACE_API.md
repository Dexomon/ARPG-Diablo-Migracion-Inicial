# REGION_TRACE_API — edran-region-trace-1
Pure RefCounted modules, independent of scene, rewards and character IO.
A owns verified choice evidence, active profile, durable transactions and view
composition. This module never updates an NPC, a layout, a service or a save.
Use after actual completed resolution of GODOT-037B, not after clicking a button.

## catalog.gd
- static get_trace(id:String)->Dictionary, list_for_zone(zone_id:String)->Array[Dictionary],
  get_choice(trace_id:String,choice_id:String)->Dictionary, validate_catalog()->bool.
  Definitions internal; unknown {} / []. Always defensive copies.
- Trace {id:String,name:String,questId:String,stepId:String,source:String,
  zoneIds:Array[String],choices:Array[Choice]}; ID trace/forest/ruin-record.
  Choice {id:String,resolutionStepId:String,effects:Array[Effect]}.
  Effect {zoneId:String,siteId:String,serviceId:String,gateId:String,visualKey:String,
  description:String}. Exactly one of siteId/serviceId nonempty. gateId optional
  reference to an existing outgoing gate, not permission. visualKey describes
  candidate representation to A; no asset promised or instantiated. No stats,
  modifier, service price, reward, new route, shortcut or new traversal.
- preserve -> archive; share -> board. Both derive from slice-ruin-record/resolve.
  f0 site shelter, r0 site ruin and i3 mapa-routes service reference.
  Catalog checks actual site, service, gate and quest branch references.

## state.gd
State exact {version:"edran-region-trace-1",characterId:String,revision:int,
choices:Array[Entry]}. Entry exactly {traceId:String,choiceId:String,receiptId:String}.
Revision = count of committed exclusive choices, 0 or 1 in this version.
IDs printable ASCII 1..96; no arbitrary payload. All scalar types strict.
Authority exact {characterId:String,activeCharacterId:String,receipts:Array[Receipt]}.
Both identities must equal state identity. receipts is the authenticated ledger
SLICE for this one trace, length 0 or 1 (not the entire quest ledger).
Receipt exact {receiptId:String,characterId:String,kind:"resolvedChoice",
questId:"slice-ruin-record",stepId:"resolve",choiceId:String,resolutionStepId:String,
zoneId:"i3",npcId:"mapa"}. A must prove actual initial evidence, completed choice
and selected ending (archive or board), the correct profile, and globally unique
receipt. Never create this from the UI/request. A retains original evidence across
reloads; if absent, identity changed, conflicts/duplicates or tampering -> fail closed.
Equality checks are structural, not cryptographic authentication.

- static empty(character_id:String)->Dictionary: canonical unselected state ({} invalid).
- static validate(state:Dictionary,authority:Dictionary)->bool: all shapes/type/
  version/revision and identity/evidence checked; reject any extra or conflicting data.
- static quote(state:Dictionary,request:Dictionary,authority:Dictionary)->Dictionary:
  request exact {traceId:String,choiceId:String,receiptId:String,revision:int};
  only revision 0, authenticated matching receipt and choice; else {}. Quote exact
  {version:"edran-region-trace-quote-1",characterId:String,revision:int (0),
  traceId:String,choiceId:String,receiptId:String}; no side effect.
- static apply(state:Dictionary,proposed:Dictionary,authority:Dictionary)->Dictionary:
  re-check same current authority, exact canonical quote, apply once on copy.
  Returns state revision 1. Exact original quote replay on same valid committed
  state returns unchanged copy (NOT a new commit); other replay, alternative branch,
  stale quote, forged data, unsupported version return {}. No mutation on success
  or rejection. A must CAS durable state by profile+revision, never overwrite with
  stale empty state; no rollback/choice switching or receipts minted here.
- static restore(raw:Dictionary,authority:Dictionary)->Dictionary: JSON decode helper,
  only converts finite numeric revision exactly 0/1 to int; validate all after
  normalization, copy result or {}. No migration or acceptance of missing receipt.
- static project(state:Dictionary,authority:Dictionary,zone_id:String)->Array[Dictionary]:
  [] for no choice/unsupported zone/authority invalid. Otherwise one Effect +
  traceId:String,choiceId:String in requested zone. Never contains opposite branch.
  No state mutation. The effect may be rendered only at an actual valid placement
  (if omitted, defer visual), or appended as descriptive line to existing guide
  interaction with A's verified access. Not an event, command or travel signal.

## Integration transaction sketch
A receives and verifies preceding quest steps and actual branch closure; persists
its single unique receipt. Derive authority for current profile. Read trace
snapshot or empty; quote with its revision, apply, CAS profile snapshot together
with receipt/quest transaction as appropriate. Present only project from committed
validated state. On replay compare unchanged revision and do not trigger another
transaction/effect or reward. If proof missing after restore, keep effects hidden
and reconcile from A's trusted ledger; do not synthesize proof or reset choices.
