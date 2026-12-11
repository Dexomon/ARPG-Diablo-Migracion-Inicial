extends RefCounted
## Legacy v19/v20: pre-kill streak controls XP; confirmed hits renew 5 seconds.
const WINDOW:=5.0
const CAP:=150
var _count:=0
var _remaining:=0.0

func multiplier()->float:
	return 1.0+minf(3.0,float(_count)/50.0)

# Called only after the arena's existing unique defeat receipt is accepted.
func record_defeat()->float:
	var prior:=multiplier()
	_count+=1
	_remaining=WINDOW
	return prior

func record_hit()->void:
	if _count>0:_remaining=WINDOW

func advance(delta:float)->void:
	if not is_finite(delta) or delta<0 or _count==0:return
	_remaining=maxf(0.0,_remaining-delta)
	if _remaining<=0:reset()

func reset()->void:
	_count=0
	_remaining=0.0

func snapshot()->Dictionary:
	return {"count":_count,"remaining":_remaining,"multiplier":multiplier()}
