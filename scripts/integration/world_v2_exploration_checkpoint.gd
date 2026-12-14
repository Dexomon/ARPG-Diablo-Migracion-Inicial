extends RefCounted
## Fog is presentation state, not proof of quest completion or access.
## Encode only actually visited zones from the validated journey.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const FORMAT:="edran-v2-exploration-1"
const MAX_CELLS:=262144

static func capture(journey:Journey,visits:Dictionary,history:Dictionary,current_fog:Dictionary)->Dictionary:
	if not is_instance_valid(journey) or not visits.has(journey.current()) or history.size()>40:return {}
	var all:=history.duplicate(true)
	all[journey.current()]=current_fog.duplicate()
	var regions:Dictionary={}
	for zone in all:
		if not zone is String or not all[zone] is Dictionary or all[zone].size()>MAX_CELLS:return {}
		var layout:=journey.layout_for(zone)
		if layout.is_empty() or not visits.has(zone):return {}
		var indices:Array[int]=[]
		for cell in all[zone]:
			if not cell is Vector2i or cell.x<0 or cell.y<0 or cell.x>=layout.width or cell.y>=layout.height or all[zone][cell]!=true:return {}
			indices.append(cell.y*int(layout.width)+cell.x)
		indices.sort()
		# Contiguous runs bound JSON size even when a whole map is explored.
		var runs:Array=[]
		for index in indices:
			if not runs.is_empty() and runs.back()[0]+runs.back()[1]==index:
				runs.back()[1]+=1
			else:runs.append([index,1])
		regions[zone]={"width":layout.width,"height":layout.height,"runs":runs}
	var payload:Dictionary={"schema":FORMAT,"regions":regions}
	return payload if not prepare(payload,journey,visits).is_empty() else {}

static func prepare(payload:Dictionary,journey:Journey,visits:Dictionary)->Dictionary:
	if not is_instance_valid(journey) or not Rules.shape(payload,["schema","regions"]) or payload.schema!=FORMAT or not payload.regions is Dictionary or payload.regions.size()>40:return {}
	if not payload.regions.has(journey.current()):return {}
	var history:Dictionary={}
	for zone in payload.regions:
		if not zone is String or not visits.has(zone):return {}
		var row=payload.regions[zone]
		var layout:=journey.layout_for(zone)
		if layout.is_empty() or not Rules.shape(row,["width","height","runs"]):return {}
		var width:int=layout.width
		var height:int=layout.height
		var total:=width*height
		if total<1 or total>MAX_CELLS or not Rules.integer(row.width,width,width,true) or not Rules.integer(row.height,height,height,true) or not row.runs is Array or row.runs.size()>total:return {}
		var cells:Dictionary={}
		var next_min:=0
		for run in row.runs:
			if not run is Array or run.size()!=2 or not Rules.integer(run[0],next_min,total-1,true) or not Rules.integer(run[1],1,total,true):return {}
			var start:=int(run[0])
			var end:=start+int(run[1])
			if end>total:return {}
			for index in range(start,end):
				@warning_ignore("integer_division")
				var cell:=Vector2i(index%width,index/width)
				cells[cell]=true
			# Adjacent runs must have been coalesced in the canonical format.
			next_min=end+1
		history[zone]=cells
	return {"history":history}
