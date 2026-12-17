extends RefCounted
const Readout=preload("horde_readout.gd")
## Use after Arena/Expedition's existing focus and warning pass, with an
## already selected current-zone list. Does not scan or alter actors.
static func sample(actors:Array,camera:Camera3D,selected:int,warnings:Dictionary,packs:Dictionary,viewport:Rect2,reserved:Array[Rect2]=[])->Dictionary:
	var rows:=Readout.capture(actors,camera,selected,warnings,packs)
	return Readout.plan(rows,viewport,Vector2(136,30),12,reserved)
