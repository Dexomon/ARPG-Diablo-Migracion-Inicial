extends RefCounted
## Perfiles originales de Edran. Unidades normalizadas; base en y=0.
const P := preload("res://scripts/interior_kit/profiles.gd")
static func make(id: String) -> ArrayMesh:
	match id:
		"root_ridge":
			return P.extrusion([Vector2(-.5,0),Vector2(.5,0),Vector2(.40,.29),Vector2(.18,.56),Vector2(.04,1),Vector2(-.22,.82),Vector2(-.39,.38)])
		"root_column":
			return P.loft([Vector2(.5,0),Vector2(.29,.13),Vector2(.21,.42),Vector2(.35,.68),Vector2(.23,.92),Vector2(.07,1)],7)
		"roof":
			return P.extrusion([Vector2(-.5,0),Vector2(.5,0),Vector2(.49,.15),Vector2(.15,.94),Vector2(-.13,1),Vector2(-.49,.20)])
		"braced_post":
			return P.extrusion([Vector2(-.35,0),Vector2(.32,0),Vector2(.22,.64),Vector2(.5,.92),Vector2(.32,1),Vector2(-.4,.82)])
		"route_notch":
			return P.extrusion([Vector2(-.5,.18),Vector2(.18,0),Vector2(.5,.5),Vector2(.12,1),Vector2(-.45,.84)])
		"broken_pier":
			return P.loft([Vector2(.5,0),Vector2(.48,.12),Vector2(.34,.18),Vector2(.37,.51),Vector2(.30,.58),Vector2(.33,.87),Vector2(.19,1)],8)
		"relief":
			return P.extrusion([Vector2(-.5,0),Vector2(.43,0),Vector2(.5,.63),Vector2(.2,1),Vector2(-.4,.83)])
		"clay_vessel":
			return P.loft([Vector2(.24,0),Vector2(.42,.12),Vector2(.5,.43),Vector2(.29,.75),Vector2(.34,.83),Vector2(.32,1)],9)
		"arch": return P.arch()
		_: return null
