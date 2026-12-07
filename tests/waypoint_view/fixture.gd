extends RefCounted
## QA data, never a gameplay provider.
static func authority(revision:int=1)->Dictionary:
	return {"characterId":"qa/waypoints","revision":revision,"currentZone":"f0",
		"discoveredZoneIds":["town","f0","f1","f2","c0"],"unlockedWaypointIds":["waypoint/town","waypoint/f0","waypoint/f1","waypoint/c0"],
		"availableWaypointIds":["waypoint/town","waypoint/f1"],"destinationReasons":{},
		"atWaypointId":"waypoint/f0","actorAlive":true,"inCombat":false,"travelBlocked":false,
		"canReturn":true,"returnReason":"","channelState":"idle","channelRemainingMs":0,"channelReason":""}
