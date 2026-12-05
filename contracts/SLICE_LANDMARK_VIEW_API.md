# SLICE_LANDMARK_VIEW_API — edran-slice-landmark-view-1
Node3D `scripts/slice_landmark_view/view.gd`, prototype only. The route is the
actual town -> f0 -> r0 -> f0 -> town graph; `static route()->Array[Dictionary]`
returns WORLD_API gate definitions, not travel requests or new gates.
Town refuge uses frozen INTERIOR_KIT in the standalone preview; this node supports
only validated f0/r0 region layouts. No changes to layout, gate, terrain materials,
colliders, actors, discovery, save, quests, sector state or camera.

- `static plan(layout:Dictionary)->Dictionary`: {} on invalid/out-of-scope.
  Returns exactly {sites:Dictionary,landmarks:Dictionary}: 028B plan_report of ALL
  canonical sites in zone and 032B plan of ALL canonical landmarks using that
  report's actual placement list. Both frozen contracts, including omitted.
- `build(layout:Dictionary,placements:Dictionary,options:Dictionary)->bool`.
  Preflight exact types and structural equality with plan(layout), rejects
  divergent/forged reports. No mutation on invalid input. This initial pilot
  deliberately supports the full deterministic planner report, not arbitrary
  subsets or alternate placements; A must reconcile other placements externally.
  options exactly {origin:Vector3 (finite, length <=100000),tileSize:int|float
  (9 f0 / 6 r0),protectedCells:Array[Vector2i] (unique in bounds, <=512)}.
  Origin is local to this Node3D and is the corner of the grid at y=ground;
  actual cell center origin + Vector3(x+.5,0,y+.5)*tileSize. A supplies currently
  reserved live actor, service, interaction and additional path cells (include
  clearance where needed), and mounts only after checking other decoration.
  An intersecting footprint is omitted altogether. Rebuild if reservations
  change, not each frame. Not a streaming manager or visibility authority.
- `inspection()->Dictionary`: {} when cleared/unbuilt. {version:String,zoneId:String,
  seed:int,origin:Vector3,tileSize:float,selected:Array[String],omitted:Array[String],
  meshes:int,lights:int,drawUpperBound:int,triangles:int,uniqueMeshes:int,
  uniqueMaterials:int,pieces:Array[Dictionary]}. A piece is
  {id:String,meshKey:String,paint:String,footprint:Rect2i,bounds:AABB}: footprint
  in cells, bounds relative to origin (not global). Copies, no node handles.
  selected/omitted are internal technical reports, do not reveal secret ID in UI.
- `clear()->void`: frees the entire generated child tree immediately, resets
  inspection. Keeps only bounded reusable mesh/material resources, freed with view.

## Routing and budgets
Selected candidate IDs: site/f0/{shelter,trail,secret}; site/r0/{ruin,camp};
landmark/f0/{ridge,bridge}; landmark/r0/{arch,pillar}. Bridge is broken abutments,
not a pass. Landmark footprints respect 032B's reserved BFS access routes and
two-cell buffers; sites use opposite corners of their own cells with a central
cross >=38% of tile width free in both axes. No collider, light, Area3D, shader
or trigger. Heights purely visual, <= one tile; do not use as walkable platform.
Secret is small unlit relief with no label/reward. A can decide whether to mount
the decorative piece before discovery, never expose its semantics.
Max 32 MeshInstance3D, 32 opaque mesh surfaces (upper bound base draws, not FPS),
zero lights/shadow-casting, <=9 shared ArrayMesh templates and <=7 materials per
view. No GPU, occlusion or dynamic actor collision guarantees; A owns runtime
composition/visibility and must avoid duplicate POI art (028B/030B/029A).
Use 035B sector intentions only for OPTIONAL decoration, not the route, colliders
or gates. Do not rebuild whole map each frame. For integration remove this
candidate view independently; no change to real travel or mission authority.
