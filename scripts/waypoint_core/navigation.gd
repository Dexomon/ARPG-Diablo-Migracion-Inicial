extends RefCounted
## Reverse breadth-first tree from a physical waypoint. Presentation only.
const STEPS: Array[Vector2i]=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
var target:=Vector2i(-1,-1)
var next_cells:Dictionary={}
var distances:Dictionary={}
func _floor(layout:Dictionary,cell:Vector2i)->bool:
	return cell.x>=0 and cell.y>=0 and cell.x<layout.width and cell.y<layout.height and layout.tiles[cell.y][cell.x]==0
func configure(layout:Dictionary,cell:Vector2i)->bool:
	target=Vector2i(-1,-1)
	next_cells.clear()
	distances.clear()
	if layout.is_empty() or not _floor(layout,cell):return false
	target=cell
	var queue:Array[Vector2i]=[cell]
	distances[cell]=0
	next_cells[cell]=cell
	var head:=0
	while head<queue.size():
		var p:=queue[head]
		head+=1
		for d in STEPS:
			var n:=p+d
			if distances.has(n) or not _floor(layout,n):continue
			distances[n]=int(distances[p])+1
			next_cells[n]=p
			queue.append(n)
	return true
func path(start:Vector2i)->Array[Vector2i]:
	var out:Array[Vector2i]=[]
	if not distances.has(start):return out
	var p:=start
	for i in int(distances[start])+1:
		out.append(p)
		if p==target:break
		p=next_cells[p]
	return out
func distance_m(start:Vector2i,tile_size:float)->int:
	return roundi(float(distances[start])*tile_size) if distances.has(start) else -1
