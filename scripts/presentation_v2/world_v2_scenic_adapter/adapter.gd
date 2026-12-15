extends RefCounted
## Caller supplies B query bound to canonical index with includesMembers=true.
const ROOT := "res://assets/edran_world_v2/"
const ZONES := {"f0":"forest","c0":"forest","h0":"forest","l0":"forest","r0":"forest","m0":"forest","s0":"forest","f1":"ash","c1":"ash","h1":"ash","l1":"ash","r1":"ash","m1":"ash","s1":"ash","f2":"frost","c2":"frost","h2":"frost","l2":"frost","r2":"frost","m2":"frost","s2":"frost","f3":"citadel","c3":"citadel","h3":"citadel","l3":"citadel","r3":"citadel","m3":"citadel","s3":"citadel","f4":"abyss","c4":"abyss","h4":"abyss","l4":"abyss","r4":"abyss","m4":"abyss","s4":"abyss"}
const ART := {"art-v2/forest/vegetation":{"biome":"forest","footprint":[3.3658,2.3636],"clearance":0.75,"files":["forest_vegetation_lod0.obj","forest_vegetation_lod1.obj"]},"art-v2/forest/rock":{"biome":"forest","footprint":[2.4688,1.9188],"clearance":0.75,"files":["forest_rock_lod0.obj","forest_rock_lod1.obj"]},"art-v2/forest/building":{"biome":"forest","footprint":[4.75,3.95],"clearance":0.75,"files":["forest_building_lod0.obj","forest_building_lod1.obj"]},"art-v2/forest/ruin":{"biome":"forest","footprint":[3.84,1.03],"clearance":0.75,"files":["forest_ruin_lod0.obj","forest_ruin_lod1.obj"]},"art-v2/forest/landmark":{"biome":"forest","footprint":[2.9,2.5],"clearance":0.75,"files":["forest_landmark_lod0.obj","forest_landmark_lod1.obj"]},"art-v2/forest/fence":{"biome":"forest","footprint":[3.27,0.3],"clearance":0.75,"files":["forest_fence_lod0.obj","forest_fence_lod1.obj"]},"art-v2/forest/root_arch":{"biome":"forest","footprint":[3.84,1.03],"clearance":0.75,"files":["forest_root_arch_lod0.obj","forest_root_arch_lod1.obj"]},"art-v2/forest/willow":{"biome":"forest","footprint":[3.3658,2.3636],"clearance":0.75,"files":["forest_willow_lod0.obj","forest_willow_lod1.obj"]},"art-v2/forest/mine_beam":{"biome":"forest","footprint":[3.84,1.03],"clearance":0.75,"files":["forest_mine_beam_lod0.obj","forest_mine_beam_lod1.obj"]},"art-v2/ash/vegetation":{"biome":"ash","footprint":[2.0492,0.5318],"clearance":0.75,"files":["ash_vegetation_lod0.obj","ash_vegetation_lod1.obj"]},"art-v2/ash/rock":{"biome":"ash","footprint":[2.4688,1.9188],"clearance":0.75,"files":["ash_rock_lod0.obj","ash_rock_lod1.obj"]},"art-v2/ash/building":{"biome":"ash","footprint":[4.5,3.7],"clearance":0.75,"files":["ash_building_lod0.obj","ash_building_lod1.obj"]},"art-v2/ash/ruin":{"biome":"ash","footprint":[3.84,1.03],"clearance":0.75,"files":["ash_ruin_lod0.obj","ash_ruin_lod1.obj"]},"art-v2/ash/landmark":{"biome":"ash","footprint":[2.9,2.5],"clearance":0.75,"files":["ash_landmark_lod0.obj","ash_landmark_lod1.obj"]},"art-v2/ash/fence":{"biome":"ash","footprint":[3.27,0.3],"clearance":0.75,"files":["ash_fence_lod0.obj","ash_fence_lod1.obj"]},"art-v2/frost/vegetation":{"biome":"frost","footprint":[2.6186,2.659],"clearance":0.75,"files":["frost_vegetation_lod0.obj","frost_vegetation_lod1.obj"]},"art-v2/frost/rock":{"biome":"frost","footprint":[2.4688,1.9188],"clearance":0.75,"files":["frost_rock_lod0.obj","frost_rock_lod1.obj"]},"art-v2/frost/building":{"biome":"frost","footprint":[4.75,3.95],"clearance":0.75,"files":["frost_building_lod0.obj","frost_building_lod1.obj"]},"art-v2/frost/ruin":{"biome":"frost","footprint":[3.84,1.03],"clearance":0.75,"files":["frost_ruin_lod0.obj","frost_ruin_lod1.obj"]},"art-v2/frost/landmark":{"biome":"frost","footprint":[2.9,2.5],"clearance":0.75,"files":["frost_landmark_lod0.obj","frost_landmark_lod1.obj"]},"art-v2/frost/fence":{"biome":"frost","footprint":[3.27,0.3],"clearance":0.75,"files":["frost_fence_lod0.obj","frost_fence_lod1.obj"]},"art-v2/citadel/vegetation":{"biome":"citadel","footprint":[2.4,0.4924],"clearance":0.75,"files":["citadel_vegetation_lod0.obj","citadel_vegetation_lod1.obj"]},"art-v2/citadel/rock":{"biome":"citadel","footprint":[2.4688,1.9188],"clearance":0.75,"files":["citadel_rock_lod0.obj","citadel_rock_lod1.obj"]},"art-v2/citadel/building":{"biome":"citadel","footprint":[4.55,3.75],"clearance":0.75,"files":["citadel_building_lod0.obj","citadel_building_lod1.obj"]},"art-v2/citadel/ruin":{"biome":"citadel","footprint":[3.84,1.03],"clearance":0.75,"files":["citadel_ruin_lod0.obj","citadel_ruin_lod1.obj"]},"art-v2/citadel/landmark":{"biome":"citadel","footprint":[2.9,2.5],"clearance":0.75,"files":["citadel_landmark_lod0.obj","citadel_landmark_lod1.obj"]},"art-v2/citadel/fence":{"biome":"citadel","footprint":[3.27,0.3],"clearance":0.75,"files":["citadel_fence_lod0.obj","citadel_fence_lod1.obj"]},"art-v2/abyss/vegetation":{"biome":"abyss","footprint":[1.6646,1.4272],"clearance":0.75,"files":["abyss_vegetation_lod0.obj","abyss_vegetation_lod1.obj"]},"art-v2/abyss/rock":{"biome":"abyss","footprint":[2.4688,1.9188],"clearance":0.75,"files":["abyss_rock_lod0.obj","abyss_rock_lod1.obj"]},"art-v2/abyss/building":{"biome":"abyss","footprint":[4.6,3.75],"clearance":0.75,"files":["abyss_building_lod0.obj","abyss_building_lod1.obj"]},"art-v2/abyss/ruin":{"biome":"abyss","footprint":[3.84,1.03],"clearance":0.75,"files":["abyss_ruin_lod0.obj","abyss_ruin_lod1.obj"]},"art-v2/abyss/landmark":{"biome":"abyss","footprint":[2.9,2.5],"clearance":0.75,"files":["abyss_landmark_lod0.obj","abyss_landmark_lod1.obj"]},"art-v2/abyss/fence":{"biome":"abyss","footprint":[3.27,0.3],"clearance":0.75,"files":["abyss_fence_lod0.obj","abyss_fence_lod1.obj"]}}
const CAP := 128
static func footprint(cell:Vector2i,asset:Dictionary,tile_size:float,quarter_turn:int)->Rect2i:
	var w:=float(asset.footprint[0 if quarter_turn%2==0 else 1])
	var h:=float(asset.footprint[1 if quarter_turn%2==0 else 0])
	var rx:=maxi(0,ceili((w*.5+float(asset.clearance)-tile_size*.5)/tile_size))
	var ry:=maxi(0,ceili((h*.5+float(asset.clearance)-tile_size*.5)/tile_size))
	return Rect2i(cell-Vector2i(rx,ry),Vector2i(rx*2+1,ry*2+1))
static func plan(context:Dictionary,requests:Array,query:Callable)->Dictionary:
	if context.get("confirmed")!=true or context.get("includesMembers")!=true or not query.is_valid() or requests.size()>CAP:return {}
	var zone=context.get("zoneId")
	var biome=context.get("biome")
	var origin=context.get("origin")
	var tile=context.get("tileSize")
	if not zone is String or not ZONES.has(zone) or ZONES[zone]!=biome or not origin is Vector3 or not origin.is_finite():return {}
	if not (tile is float or tile is int) or not is_finite(float(tile)) or float(tile)<.5 or float(tile)>16:return {}
	var ids:={}
	var accepted:Array[Dictionary]=[]
	var skipped:Array[String]=[]
	for row in requests:
		if not row is Dictionary or row.get("confirmed")!=true or not row.get("id") is String or row.id.is_empty() or ids.has(row.id):return {}
		ids[row.id]=true
		if not row.get("siteVisible") is bool or not row.get("siteId") is String or row.siteId.is_empty():return {}
		if not row.siteVisible:
			# Do not return hidden site ID or create a landmark.
			continue
		if not row.get("assetId") is String or not ART.has(row.assetId) or ART[row.assetId].biome!=biome:return {}
		if not row.get("cell") is Vector2i or not row.get("siteCell") is Vector2i or row.cell.distance_to(row.siteCell)>8:return {}
		if not row.get("lod") is int or row.lod not in [0,1] or not row.get("quarterTurn") is int or row.quarterTurn not in [0,1,2,3]:return {}
		var asset:Dictionary=ART[row.assetId]
		var rect:=footprint(row.cell,asset,float(tile),row.quarterTurn)
		var result=query.call(rect)
		if not result is Dictionary or not result.get("ok") is bool:return {}
		if not result.ok or accepted.any(func(r):return r.rect.intersects(rect)):
			skipped.append(row.id)
			continue
		var position:Vector3=origin+Vector3((row.cell.x+.5)*float(tile),0,(row.cell.y+.5)*float(tile))
		accepted.append({"id":row.id,"assetId":row.assetId,"path":ROOT+asset.files[row.lod],"position":position,"quarterTurn":row.quarterTurn,"rect":rect,"lod":row.lod})
	return {"zoneId":zone,"rows":accepted,"skipped":skipped,"runtimeEnabled":false}
static func build_preview(p:Dictionary)->Node3D:
	# Only call on own plan, never arbitrary path strings. No colliders.
	if p.get("runtimeEnabled")!=false or not p.get("rows") is Array or p.rows.size()>CAP:return null
	var root:=Node3D.new()
	for row in p.rows:
		if not row is Dictionary or not ART.has(row.get("assetId")) or not row.get("lod") is int or row.lod not in [0,1]:
			root.free()
			return null
		var path:String=ROOT+ART[row.assetId].files[row.lod]
		if row.get("path")!=path or not row.get("position") is Vector3 or not row.position.is_finite() or not row.get("quarterTurn") is int or row.quarterTurn not in [0,1,2,3]:
			root.free()
			return null
		var mesh:=load(path) as Mesh if ResourceLoader.exists(path,"Mesh") else null
		if mesh==null:continue
		var n:=MeshInstance3D.new()
		n.mesh=mesh
		n.position=row.position
		n.rotation.y=float(row.quarterTurn)*PI*.5
		root.add_child(n)
	return root
