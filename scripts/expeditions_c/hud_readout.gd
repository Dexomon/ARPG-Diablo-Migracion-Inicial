extends RefCounted
## Present only values exposed by the actor and skill runtime.
const RESOURCE_NAMES := {"guerrero":"Furia","cazador":"Energía","arcanista":"Maná","paladín":"Fe","asesino":"Combo","nigromante":"Esencia","monje":"Ki"}
const RESOURCE_COLORS := {"guerrero":"#c47b43","cazador":"#d9b858","arcanista":"#579bda","paladín":"#d3b85f","asesino":"#a285cb","nigromante":"#69b887","monje":"#69b2d0"}
const HALF_WIDTH := 396.0

static func bar_scale(width: float, campaign: bool) -> float:
	# Campaign reserves a bottom-right map (arena._fit_minimaps). Expedition
	# maps use the upper-right instead. Keep a gap outside the widest wing.
	var inset := 12.0
	if campaign:
		inset = clampf((width-650.0)*.5-20.0,80.0,200.0)+12.0
	return clampf((width*.5-inset)/HALF_WIDTH,0.0,1.0)

static func ratio(current: float, maximum: float) -> float:
	return clampf(current/maximum,0.0,1.0) if maximum>0 else 0.0

static func seconds(left: float) -> String:
	return "%.1fs" % (ceilf(left*10)*.1)

static func skill(slot: Dictionary, quote: Dictionary, busy: bool) -> void:
	var reason: String = quote.reason
	var remaining: float = quote.remaining
	var charges: int = quote.get("charges",-1)
	var duration: float = quote.get("cooldownSeconds",0.0)
	var caption := ""
	var ready: bool = quote.allowed and not busy
	match reason:
		"locked": caption = "Nv %d" % slot.unlock
		"resource": caption = "Sin recurso"
		"pending": caption = "Pendiente"
		"return": caption = "Volver " + seconds(quote.beaconRemaining)
		"channel": caption = "Canal"
		"cooldown": caption = seconds(remaining)
		"ok": caption = "Espera" if busy else ""
		_: caption = "—"
	if reason in ["locked","pending","return","channel"]:
		charges = -1
	if charges >= 0 and caption.is_empty():
		caption = "%d/2" % charges
	slot.status = caption
	slot.ready = ready
	slot.reason = reason
	slot.charges = charges
	slot.duration = duration
	slot.cost = quote.get("cost",0)
	slot.rune = quote.get("effectSpec",{}).get("rune",{}).get("name","")
	# A partly charged skill can be used while its next charge regenerates.
	# Keep that timer separate from the shorter lockout after the last cast.
	slot.refill = -1.0
	if charges >= 0 and quote.get("rechargeRemaining",0.0)>0 and duration>0:
		slot.refill = 1.0-ratio(quote.rechargeRemaining,duration)
	elif reason=="cooldown" and duration>0:
		slot.refill = 1.0-ratio(remaining,duration)

static func hover_index(point: Vector2, count: int) -> int:
	if point.y < -36 or point.y > 26: return -1
	var i := floori((point.x+228)/76.0)
	if i<0 or i>=count or absf(point.x-(-190.0+76*i))>34: return -1
	return i

static func description(slot: Dictionary, resource: String) -> PackedStringArray:
	var header := str(slot.name)
	if not str(slot.rune).is_empty():
		header += " · " + str(slot.rune)
	var detail := "%d de %s   ·   Recarga %.1f s" % [slot.cost,resource,slot.duration]
	match slot.reason:
		"return": detail = slot.status + " · Regresá a tu marca"
		"locked": detail = "Disponible a partir del nivel %d" % slot.unlock
		"pending": detail = "Habilidad pendiente de implementación"
		"channel": detail = "Canalización en curso"
		"invalid": detail = "Habilidad no disponible"
	return PackedStringArray([header,detail])
