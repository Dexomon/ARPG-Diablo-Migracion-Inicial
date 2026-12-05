# SLICE_QUEST_API — edran-slice-quest-1
Read-only candidate content. Preload scripts/slice_quest_core/catalog.gd (RefCounted).
A remains sole authority for profile, activation, sequential steps, event receipts,
travel, campaign, journal, choice persistence and rewards. No new event listener,
counter, choice executor or save format. The technical act is not the complete
narrative Act I; campaign_core and quest_core remain unchanged.

## API
- list_types() -> Array[Dictionary]: id:String, implemented:bool, description:String.
- get_quest(id:String) -> Dictionary; list_for_zone(zone_id:String) -> Array[Dictionary].
  Authoring/validation only. Full definitions contain spoilers; NEVER send them
  to the player journal, UI or untrusted client. Unknown returns {} / [].
- validate_chain() -> bool: checks all authored references, dependency order (DAG),
  unique step IDs and choice-to-resolution bijection.
- describe_step(quest_id:String,step_id:String,authority:Dictionary={}) -> Dictionary:
  the ONLY player-facing projection. {} without authorization. Copy of Step plus
  questId:String, title:String, and choices:Array only on an unselected choice step.
  Does not independently verify events. A must produce visibility from actual
  evidence, not from UI or arbitrary caller claims.

Quest: id/title:String, types/zoneIds/prerequisites/campaignPrerequisites:Array[String],
discoverySiteId:String (empty if not secret), steps:Array[Step], choices:Array[Choice],
rewardKind:String (description, never grant). Step: id/zoneId/evidenceKind/referenceId/
journal/dialogue/npcId/requiresChoice:String. Empty NPC/dialogue/choice means absent.
IDs scoped to quest; canonical visibility key questId + "/" + stepId. Steps ordered;
each straight-line step requires prior evidence, except branches: after resolve,
only selected corresponding resolution step is required. All campaign steps are
projections of the existing exact objective IDs; zone is diary context (not a
new constraint on elite counters). Evidence kinds:
- campaign: A's completion of the referenced campaign objective (counts unchanged).
- gate: actual successful travel through exact WORLD_API directed gate.
- npc: actual authorized interaction with referenced technical NPC in zone.
- site: actual discovery/inspection at a valid planned site; no reward or new entity.
- choice: A's exclusive durable decision receipt at the referenced NPC, after prerequisite
  evidence. Choice {id:String,label:String,resolutionStepId:String,description:String}.
  For 039B: quest slice-ruin-record, step resolve, choices preserve/share, zone i3,
  NPC mapa. A must verify selected choice, actor and real preceding evidence before
  presenting a receipt. No receipt manufactured here.

Authority: exactly {characterId:String, activeCharacterId:String,
visibleStepIds:Array[String], completedQuestIds:Array[String],
completedCampaignIds:Array[String], discoveredSiteIds:Array[String],
choices:Dictionary[String,String]}. IDs nonempty <=96 chars, arrays <=128 unique
strings, choices only slice-ruin-record -> preserve/share. Identity equality required.
A provides only player-authorized visible steps, including history if appropriate;
secret requires discoveredSiteIds and campaign prerequisite, branch requires selection.
Always fresh copy. No authorization based solely on visited zone or quest ID.
If a candidate site is absent/omitted in a generated layout A must not activate the
dependent mission until a reachable valid placement is established. No fallback
gate, arbitrary coordinate, forced encounter or skipped requirement.
