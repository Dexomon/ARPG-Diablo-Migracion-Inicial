extends Node3D
## Common transient activity boundary. Concrete runs retain their own authority.
signal defeat_recorded(event:Dictionary)
signal reward_confirmed(event:Dictionary,profile:Dictionary,difficulty:int)
func entrance()->Vector3:return Vector3.ZERO
func exit_position()->Vector3:return Vector3.ZERO
func interaction()->String:return ""
func finish(_kind:String)->bool:return false
func snapshot()->Dictionary:return {}
func layout_snapshot()->Dictionary:return {}
func cell_at(_pos:Vector3)->Vector2i:return Vector2i.ZERO
func advance(_delta:float)->void:pass
